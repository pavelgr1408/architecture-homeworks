package main

import (
	"context"
	"encoding/json"
	"errors"
	"log"
	"net/http"
	"os"
	"strings"
	"time"

	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgxpool"
)

type user struct {
	ID    string `json:"id"`
	Name  string `json:"name"`
	Email string `json:"email"`
}

func respond(w http.ResponseWriter, status int, data any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	if data != nil {
		_ = json.NewEncoder(w).Encode(data)
	}
}

func fail(w http.ResponseWriter, err error) {
	var pgErr *pgconn.PgError
	switch {
	case errors.Is(err, pgx.ErrNoRows):
		respond(w, 404, map[string]string{"error": "user not found"})
	case errors.As(err, &pgErr) && pgErr.Code == "23505":
		respond(w, 409, map[string]string{"error": "email already exists"})
	case errors.As(err, &pgErr) && pgErr.Code == "22P02":
		respond(w, 400, map[string]string{"error": "invalid user id"})
	default:
		respond(w, 500, map[string]string{"error": "database error"})
	}
}

func input(w http.ResponseWriter, r *http.Request) (user, bool) {
	var u user
	decoder := json.NewDecoder(http.MaxBytesReader(w, r.Body, 4096))
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(&u); err != nil {
		respond(w, 400, map[string]string{"error": "invalid JSON"})
		return u, false
	}
	u.Name = strings.TrimSpace(u.Name)
	u.Email = strings.ToLower(strings.TrimSpace(u.Email))
	if u.ID != "" || len(u.Name) == 0 || len(u.Name) > 200 || len(u.Email) > 254 || !strings.Contains(u.Email, "@") {
		respond(w, 400, map[string]string{"error": "name and email required"})
		return u, false
	}
	return u, true
}

func main() {
	cfg, err := pgxpool.ParseConfig("")
	if err != nil {
		log.Fatal("invalid database configuration")
	}
	ctx := context.Background()
	db, err := pgxpool.NewWithConfig(ctx, cfg)
	if err != nil {
		log.Fatal("database initialization failed")
	}
	defer db.Close()
	if len(os.Args) == 2 && os.Args[1] == "--migrate-only" {
		_, err := db.Exec(ctx, `CREATE TABLE IF NOT EXISTS users (id UUID PRIMARY KEY DEFAULT gen_random_uuid(), name VARCHAR(200) NOT NULL, email VARCHAR(254) UNIQUE NOT NULL)`)
		if err != nil {
			log.Fatal("migration failed")
		}
		log.Print("migration completed")
		return
	}
	mux := http.NewServeMux()
	mux.HandleFunc("GET /health/", func(w http.ResponseWriter, r *http.Request) { respond(w, 200, map[string]string{"status": "UP"}) })
	mux.HandleFunc("GET /actuator/health", func(w http.ResponseWriter, r *http.Request) {
		if err := db.Ping(r.Context()); err != nil {
			respond(w, 503, map[string]string{"status": "DOWN"})
			return
		}
		respond(w, 200, map[string]string{"status": "UP"})
	})
	mux.HandleFunc("POST /users", func(w http.ResponseWriter, r *http.Request) {
		u, ok := input(w, r)
		if !ok {
			return
		}
		err := db.QueryRow(r.Context(), `INSERT INTO users(name,email) VALUES ($1,$2) RETURNING id`, u.Name, u.Email).Scan(&u.ID)
		if err != nil {
			fail(w, err)
			return
		}
		w.Header().Set("Location", "/users/"+u.ID)
		respond(w, 201, u)
	})
	mux.HandleFunc("GET /users/{id}", func(w http.ResponseWriter, r *http.Request) {
		var u user
		err := db.QueryRow(r.Context(), `SELECT id,name,email FROM users WHERE id=$1`, r.PathValue("id")).Scan(&u.ID, &u.Name, &u.Email)
		if err != nil {
			fail(w, err)
			return
		}
		respond(w, 200, u)
	})
	mux.HandleFunc("PUT /users/{id}", func(w http.ResponseWriter, r *http.Request) {
		u, ok := input(w, r)
		if !ok {
			return
		}
		err := db.QueryRow(r.Context(), `UPDATE users SET name=$2,email=$3 WHERE id=$1 RETURNING id`, r.PathValue("id"), u.Name, u.Email).Scan(&u.ID)
		if err != nil {
			fail(w, err)
			return
		}
		respond(w, 200, u)
	})
	mux.HandleFunc("DELETE /users/{id}", func(w http.ResponseWriter, r *http.Request) {
		result, err := db.Exec(r.Context(), `DELETE FROM users WHERE id=$1`, r.PathValue("id"))
		if err != nil {
			fail(w, err)
			return
		}
		if result.RowsAffected() == 0 {
			fail(w, pgx.ErrNoRows)
			return
		}
		w.WriteHeader(204)
	})
	port := os.Getenv("HTTP_PORT")
	if port == "" {
		port = "8080"
	}
	server := &http.Server{Addr: ":" + port, Handler: mux, ReadHeaderTimeout: 5 * time.Second, ReadTimeout: 10 * time.Second, WriteTimeout: 10 * time.Second}
	log.Fatal(server.ListenAndServe())
}
