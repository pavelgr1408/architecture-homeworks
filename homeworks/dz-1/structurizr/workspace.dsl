    workspace {

    model {
        user_client = person "Пользователь" {
            description "Клиент мобильного и web приложения"
            tags "Person: Client"
        }
        user_staff = person "Сотрудник кафе" {
            description "Сотрудник кафе"
            tags "Person: Employee"
        }
        user_staff2 = person "Владелец франшизы" {
            description "Владелец франшизы"
            tags "Person: Employee"
        }
        user_staff3 = person "Сотрудник головной компании" {
            description "Сотрудник головной компании"
            tags "Person: Employee"
        }
        sys_paymentGateway = softwareSystem "Платежный шлюз" {
            description "Внешняя платежная система"
            tags "Context: External"
        }
        sys_FCM = softwareSystem "Firebase Cloud Messaging" {
            description "Firebase Cloud Messaging"
            tags "Context: External"
        }
        sys_apple = softwareSystem "Apple Push Notification service" {
            description "Apple Push Notification service"
            tags "Context: External"
        }
        sys_huawei = softwareSystem "Huawei Mobile Services" {
            description "Huawei Mobile Services"
            tags "Context: External"
        }
        sys_posSystem = softwareSystem "Кассовая система" {
            description "POS/касса ресторана: наличные, карта на терминале, фискализация"
            tags "Context: External"
        }
        sys_maps = softwareSystem "Платформа карт. Яндекс-карты" {
            description "латформа карт. Яндекс-карты"
            tags "Context: External"
        }
        sys_deliverySystem = softwareSystem "Курьерская система" {
            description "Внешняя система доставки и оплаты мерчантов"
            tags "Context: External"
        }
        sys_orderProductionSystem = softwareSystem "Система производства" {
            description "Система производства/приготовления"
            tags "Context: Common"
        }
        sys_orderSystem = softwareSystem "Система управления заказами" {
            description "Платформа управления заказами"
            tags "Context: Product"
            cont_mobileAppleApp = container "mobile-app-apple" {
                description "Мобильное приложение клиента apple"
                technology "Swift"
                tags "Container: Mobile GUI"
                rel_con_1 = user_client -> this "Использует" {
                    tags "Relation: Uses"
                }
                rel_con_2 = sys_apple -> this "Отправка push" {
                    tags "Relation: Asynchronous"
                }
                rel_con_3 = this -> sys_maps "Mapkit карт" "HTTP" {
                    tags "Relation: Asynchronous"
                }
                //rel_depl_01 = sys_apple -> this "Взаимодействует" {
                //    tags "Relation: Asynchronous"
                //}
                rel_depl_02 = this -> sys_maps "Взаимодействует" "HTTP" {
                    tags "Relation: Asynchronous"
                }
            }
            cont_mobileAndroidApp = container "mobile-app-Android" {
                description "Мобильное приложение клиента Android"
                technology "Kotlin"
                tags "Container: Mobile GUI"
                rel_con_4 = user_client -> this "Использует" {
                    tags "Relation: Uses"
                }
                rel_con_5 = sys_FCM -> this "Отправка push" {
                    tags "Relation: Asynchronous"
                }
                rel_con_6 = sys_huawei -> this "Отправка push" {
                    tags "Relation: Asynchronous"
                }
                rel_con_7 = this -> sys_maps "Mapkit карт" "HTTP" {
                    tags "Relation: Asynchronous"
                }
                //rel_depl_03 = sys_FCM -> this "Взаимодействует" {
                //    tags "Relation: Asynchronous"
                //}
                //rel_depl_04 = sys_huawei -> this "Взаимодействует" {
                //    tags "Relation: Asynchronous"
                //}
                rel_depl_05 = this -> sys_maps "Взаимодействует" "HTTP" {
                    tags "Relation: Asynchronous"
                }
            }
            cont_webApp = container "web-app" {
                description "Web интерфейс клиента"
                technology "Web Application"
                tags "Container: Web GUI"
                rel_con_8 = user_client -> this "Использует" {
                    tags "Relation: Uses"
                }
                rel_con_9 = this -> sys_maps "Mapkit карт" "HTTP" {
                    tags "Relation: Asynchronous"
                }
                rel_depl_06 = this -> sys_maps "Взаимодействует" "HTTP" {
                    tags "Relation: Asynchronous"
                }
            }
            cont_webAppStaff = container "web-app-staff" {
                description "Web интерфейс персонала"
                technology "Web Application"
                tags "Container: Web GUI"
                rel_con_10 = user_staff -> this "Использует" {
                    tags "Relation: Uses"
                }
                rel_con_11 = user_staff2 -> this "Управляет локальными акциями" {
                    tags "Relation: Uses"
                }
                rel_con_12 = user_staff3 -> this "Управления национальными акциями" {
                    tags "Relation: Uses"
                }
            }
            db_restaurantDb = container "restaurant-db" {
                description "Данные ресторанов"
                technology "PostgreSQL"
                tags "Container: Database"
            }
            cont_restaurantApi = container "restaurant-service" {
                description "Сервис ресторанов"
                technology "Java, Spring Boot"
                tags "Container: Backend Service"
                rel_con_13 = this -> db_restaurantDb "CRUD операции" "JDBC" {
                    tags "Relation: Synchronous"
                }
                rel_depl_07 = this -> db_restaurantDb "Взаимодействует" "JDBC" {
                    tags "Relation: Synchronous"
                }
            }
            db_menuDb = container "menu-db" {
                description "Данные меню"
                technology "PostgreSQL"
                tags "Container: Database"
            }
            cont_menuApi = container "menu-service" {
                description "Сервис управления меню"
                technology "Java, Spring Boot"
                tags "Container: Backend Service"
                rel_con_14 = this -> db_menuDb "CRUD операции" "JDBC" {
                    tags "Relation: Synchronous"
                }
                rel_depl_08 = this -> db_menuDb "Взаимодействует" "JDBC" {
                    tags "Relation: Synchronous"
                }
            }
            db_loyaltyDb = container "loyalty-db" {
                description "Данные лояльности"
                technology "PostgreSQL"
                tags "Container: Database"
            }
            cont_loyaltyApi = container "loyalty-service" {
                description "Акции, промокоды и скидки"
                technology "Java, Spring Boot"
                tags "Container: Backend Service"
                rel_con_15 = this -> db_loyaltyDb "CRUD операции" "JDBC" {
                    tags "Relation: Synchronous"
                }
                rel_depl_09 = this -> db_loyaltyDb "Взаимодействует" "JDBC" {
                    tags "Relation: Synchronous"
                }
            }
            db_ordersDb = container "orders-db" {
                description "Данные заказов"
                technology "PostgreSQL"
                tags "Container: Database"
            }
            cont_ordersApi = container "orders-service" {
                description "Корзина и оформление заказа"
                technology "Java, Spring Boot"
                tags "Container: Backend Service"
                rel_con_16 = this -> db_ordersDb "CRUD операции" "JDBC" {
                    tags "Relation: Synchronous"
                }
                rel_depl_10 = this -> db_ordersDb "Взаимодействует" "JDBC" {
                    tags "Relation: Synchronous"
                }
            }
            db_paymentsDb = container "payment-db" {
                description "Данные платежей"
                technology "PostgreSQL"
                tags "Container: Database"
            }
            cont_paymentsApi = container "payment-service" {
                description "Обработка платежей"
                technology "Java, Spring Boot"
                tags "Container: Backend Service"
                rel_con_17 = this -> db_paymentsDb "CRUD операции" "JDBC" {
                    tags "Relation: Synchronous"
                }
                rel_con_18 = this -> sys_paymentGateway "Инициализация оплаты/получение платежной ссылки" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_19 = this -> sys_paymentGateway "Запрос статуса оплаты" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_20 = sys_paymentGateway -> this "Статус оплаты" "Webhook" {
                    tags "Relation: Asynchronous"
                }
                rel_con_21 = this -> sys_posSystem "Инициализация оплаты на кассе/терминале" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_22 = sys_posSystem -> this "Подтверждение оплаты при получении" "Webhook" {
                    tags "Relation: Asynchronous"
                }
                rel_depl_11 = this -> db_paymentsDb "Взаимодействует" "JDBC" {
                    tags "Relation: Synchronous"
                }
                rel_depl_12 = this -> sys_paymentGateway "Взаимодействует" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_13 = sys_paymentGateway -> this "Взаимодействует" "Webhook" {
                    tags "Relation: Asynchronous"
                }
                rel_depl_14 = this -> sys_posSystem "Взаимодействует" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_15 = sys_posSystem -> this "Взаимодействует" "Webhook" {
                    tags "Relation: Asynchronous"
                }
            }
            db_deliveryDb = container "delivery-db" {
                description "Данные доставки"
                technology "PostgreSQL"
                tags "Container: Database"
            }
            db_deliveryRedis = container "delivery-Redis" {
                description "Координаты курьера"
                technology "Redis"
                tags "Container: Database"
            }
            cont_deliveryApi = container "delivery-service" {
                description "Интеграция доставки"
                technology "Java, Spring Boot"
                tags "Container: Backend Service"
                rel_con_23 = this -> db_deliveryDb "CRUD операции" "JDBC" {
                    tags "Relation: Synchronous"
                }
                rel_con_24 = this -> db_deliveryRedis "Запись координат курьера" "RESP" {
                    tags "Relation: Synchronous"
                }
                rel_con_25 = this -> sys_deliverySystem "Поиск курьера" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_26 = this -> sys_deliverySystem "Получить координаты курьера (пулинг)" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_27 = sys_deliverySystem -> this "Статус доставки" "Webhook" {
                    tags "Relation: Asynchronous"
                }
                rel_con_28 = this -> sys_deliverySystem "Передать линк на оплату" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_29 = this -> sys_deliverySystem "Запросить статус" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_16 = this -> db_deliveryDb "Взаимодействует" "JDBC" {
                    tags "Relation: Synchronous"
                }
                rel_depl_17 = this -> db_deliveryRedis "Взаимодействует" "RESP" {
                    tags "Relation: Synchronous"
                }
                rel_depl_18 = this -> sys_deliverySystem "Взаимодействует" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_19 = sys_deliverySystem -> this "Взаимодействует" "Webhook" {
                    tags "Relation: Asynchronous"
                }
            }
            db_authDb = container "auth-db" {
                description "Пользователи"
                technology "PostgreSQL"
                tags "Container: Database"
            }
            cont_authApi = container "auth-service" {
                description "Авторизация пользователей"
                technology "Java, Spring Boot"
                tags "Container: Backend Service"
                rel_con_30 = this -> db_authDb "CRUD операции" "JDBC" {
                    tags "Relation: Synchronous"
                }
                rel_depl_20 = this -> db_authDb "Взаимодействует" "JDBC" {
                    tags "Relation: Synchronous"
                }
            }
            db_notificationDb = container "notification-db" {
                description "Данные уведомлений"
                technology "PostgreSQL"
                tags "Container: Database"
            }
            cont_notificationApi = container "notification-service" {
                description "Сервис уведомлений"
                technology "Java, Spring Boot"
                tags "Container: Backend Service"
                rel_con_31 = this -> db_notificationDb "CRUD операции" "JDBC" {
                    tags "Relation: Synchronous"
                }
                rel_con_32 = this -> sys_apple "Отправить уведомления на apple" "HTTP" {
                    tags "Relation: Synchronous"
                }
                rel_con_33 = this -> sys_FCM "Отправить уведомления на android" "HTTP" {
                    tags "Relation: Synchronous"
                }
                rel_con_34 = this -> sys_huawei "Отправить уведомления на android-huawei" "HTTP" {
                    tags "Relation: Synchronous"
                }
                rel_depl_21 = this -> db_notificationDb "Взаимодействует" "JDBC" {
                    tags "Relation: Synchronous"
                }
                rel_depl_22 = this -> sys_apple "Взаимодействует" "HTTP" {
                    tags "Relation: Synchronous"
                }
                rel_depl_23 = this -> sys_FCM "Взаимодействует" "HTTP" {
                    tags "Relation: Synchronous"
                }
                rel_depl_24 = this -> sys_huawei "Взаимодействует" "HTTP" {
                    tags "Relation: Synchronous"
                }
            }
            cont_apiGateway = container "api-gateway" {
                description "Единая точка входа"
                technology "API Gateway"
                tags "Container: Backend Service"
                rel_con_35 = this -> cont_restaurantApi "Получение ресторанов" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_36 = this -> cont_menuApi "Получение меню" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_37 = this -> cont_loyaltyApi "Получение/управление акциями" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_38 = this -> cont_ordersApi "Создание заказа" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_39 = this -> cont_paymentsApi "Оплата заказа" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_40 = this -> cont_authApi "Авторизация" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_41 = this -> cont_notificationApi "Получить разрешения и push-токен" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_42 = this -> cont_deliveryApi "Получение информации о доставке/курьере" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_43 = this -> cont_deliveryApi "Получить координаты курьера (пулинг)" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_44 = this -> cont_ordersApi "Поиск заказа и отметка выдачи (персонал)" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_45 = cont_mobileAppleApp -> this "Выполнить запрос пользователя" "HTTPS REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_46 = cont_mobileAndroidApp -> this "Выполнить запрос пользователя" "HTTPS REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_47 = cont_webApp -> this "Выполнить запрос пользователя" "HTTPS REST" {
                    tags "Relation: Synchronous"
                }
                rel_con_48 = cont_webAppStaff -> this "Выполнить запрос персонала" "HTTPS REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_25 = this -> cont_restaurantApi "Взаимодействует" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_26 = this -> cont_menuApi "Взаимодействует" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_27 = this -> cont_loyaltyApi "Взаимодействует" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_28 = this -> cont_ordersApi "Взаимодействует" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_29 = this -> cont_paymentsApi "Взаимодействует" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_30 = this -> cont_authApi "Взаимодействует" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_31 = this -> cont_notificationApi "Взаимодействует" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_32 = this -> cont_deliveryApi "Взаимодействует" "HTTP REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_33 = cont_mobileAppleApp -> this "Взаимодействует" "HTTPS REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_34 = cont_mobileAndroidApp -> this "Взаимодействует" "HTTPS REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_35 = cont_webApp -> this "Взаимодействует" "HTTPS REST" {
                    tags "Relation: Synchronous"
                }
                rel_depl_36 = cont_webAppStaff -> this "Взаимодействует" "HTTPS REST" {
                    tags "Relation: Synchronous"
                }
            }
            cont_broker = container "kafka" {
                description "Message Broker"
                tags "Container_vertically: Message Broker"
                rel_con_49 = cont_ordersApi -> this "produser.orders.state: Передача заказа" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_50 = this -> cont_paymentsApi "consumer.orders.state: Получение заказа" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_51 = cont_paymentsApi -> this "produser.orders.payments.link: Передача платежной ссылки" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_52 = cont_paymentsApi -> this "produser.orders.payments.status: Передать статус оплаты" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_53 = cont_loyaltyApi -> this "produser.promotions.discount: Передача промо и акций" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_54 = this -> cont_ordersApi "consumer.promotions.discount: Получение промо и акций" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_55 = this -> sys_orderProductionSystem "consumer.orders.state: Получение заказа на приготовление" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_56 = sys_orderProductionSystem -> this "produser.orders.dish.status: Передача статусов блюд" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_57 = this -> cont_ordersApi "consumer.orders.dish.status: Получение статусов блюд" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_58 = this -> cont_ordersApi "consumer.orders.payments.status: Получение статусов оплаты" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_59 = this -> cont_deliveryApi "consumer.orders.payments.link: Получение платежной ссылки" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_60 = this -> cont_deliveryApi "consumer.orders.state: Получение заказа для доставки" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_61 = cont_deliveryApi -> this "produser.orders.delivery.status: Передача статуса доставки" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_62 = this -> cont_ordersApi "consumer.orders.delivery.status: Получение статусов доставки" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_63 = cont_ordersApi -> this "produser.orders.status: Передача статуса заказа" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_64 = this -> cont_notificationApi "consumer.orders.status: Получение статуса заказа" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_65 = sys_orderProductionSystem -> this "produser.production.lead.time: Время загрузки производства блюд" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_66 = this -> cont_ordersApi "consumer.production.lead.time: Время загрузки производства блюд" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_con_67 = this -> cont_paymentsApi "consumer.orders.status: Получение статуса заказа" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_depl_37 = cont_ordersApi -> this "Взаимодействует in/out" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_depl_38 = cont_paymentsApi -> this "Взаимодействует in/out" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_depl_39 = cont_loyaltyApi -> this "Взаимодействует" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_depl_40 = sys_orderProductionSystem -> this "Взаимодействует in/out" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_depl_41 = cont_deliveryApi -> this "Взаимодействует in/out" "Kafka" {
                    tags "Relation: Asynchronous"
                }
                rel_depl_42 = cont_notificationApi -> this "Взаимодействует" "Kafka" {
                    tags "Relation: Asynchronous"
                }
            }
        }
        production = deploymentEnvironment "Production" {
            active_group = deploymentGroup "ACTIVE"
            passive_group = deploymentGroup "PASSIVE"
            client_group = deploymentGroup "CLIENT"

            client_zone = deploymentNode "Клиентская зона" {
                description "Runtime клиентских приложений вне ЦОД; мобильные приложения выполняются на устройствах, web-приложения — в браузерах"
                technology "Client Devices / Web Browsers"
                tags "Deployment: Client Zone"
                properties {
                    "Addressing" "Dynamic client IP"
                    "API entry" "DNS/GSLB 10.10.1.10:53 / 10.20.1.10:53"
                }

                client_ios = deploymentNode "iOS device" {
                    description "Устройство пользователя с установленным mobile-app-apple"
                    technology "iOS"
                    tags "Deployment: Client Device"
                    properties {
                        "Addressing" "Dynamic client IP"
                    }
                    ci_client_apple = containerInstance cont_mobileAppleApp client_group
                }

                client_android = deploymentNode "Android device" {
                    description "Устройство пользователя с установленным mobile-app-Android"
                    technology "Android"
                    tags "Deployment: Client Device"
                    properties {
                        "Addressing" "Dynamic client IP"
                    }
                    ci_client_android = containerInstance cont_mobileAndroidApp client_group
                }

                client_web = deploymentNode "Browser — клиент" {
                    description "Browser runtime клиентского web-приложения"
                    technology "Web Browser"
                    tags "Deployment: Client Device"
                    properties {
                        "Addressing" "Dynamic client IP"
                    }
                    ci_client_web = containerInstance cont_webApp client_group
                }

                client_web_staff = deploymentNode "Browser — персонал" {
                    description "Browser runtime web-приложения персонала"
                    technology "Web Browser"
                    tags "Deployment: Client Device"
                    properties {
                        "Addressing" "Dynamic client IP"
                    }
                    ci_client_web_staff = containerInstance cont_webAppStaff client_group
                }
            }

            global_edge = deploymentNode "Глобальная пограничная зона" {
                description "Глобальная точка управления трафиком перед двумя ЦОД"
                technology "DNS/GSLB"
                tags "Deployment: Edge"
                properties {
                    "Active DNS/GSLB" "10.10.1.10:53"
                    "Passive DNS/GSLB" "10.20.1.10:53"
                }

                dns_gslb = infrastructureNode "DNS/GSLB" {
                    description "Выбор активного ЦОД и переключение на резервный ЦОД"
                    technology "Authoritative DNS + GSLB"
                    tags "Deployment: Edge Component"
                    properties {
                        "Active IP:port" "10.10.1.10:53"
                        "Passive IP:port" "10.20.1.10:53"
                    }
                }
            }

            dc_active = deploymentNode "ЦОД-1 — ACTIVE" {
                description "Основной ЦОД; обслуживает пользовательский и интеграционный трафик"
                technology "Data Center"
                tags "Deployment: Active DC"
                properties {
                    "Address space" "10.10.0.0/16"
                    "Role" "ACTIVE"
                }

                edge_active = deploymentNode "Пограничная зона ЦОД-1" {
                    description "Защита и балансировка входящего трафика активного ЦОД"
                    technology "Edge Security"
                    tags "Deployment: Edge"
                    properties {
                        "Network" "10.10.10.0/24"
                    }

                    anti_ddos_active = infrastructureNode "Anti-DDoS L3/L4" {
                        description "Фильтрация volumetric и protocol атак на L3/L4"
                        technology "Anti-DDoS L3/L4"
                        tags "Deployment: Edge Component"
                        properties {
                            "IP:port" "10.10.10.10:443"
                        }
                    }

                    waf_active = infrastructureNode "WAF L7" {
                        description "Фильтрация HTTP(S) запросов на уровне L7"
                        technology "Web Application Firewall"
                        tags "Deployment: Edge Component"
                        properties {
                            "IP:port" "10.10.10.20:443"
                        }
                    }

                    lb_active = infrastructureNode "Load Balancer" {
                        description "Балансировка трафика и TLS-терминация"
                        technology "L7 Load Balancer, TLS termination"
                        tags "Deployment: Edge Component"
                        properties {
                            "IP:port" "10.10.10.30:443"
                            "TLS" "termination"
                        }
                    }
                }

                k8s_active = deploymentNode "Kubernetes — ACTIVE" {
                    description "Основной Kubernetes-кластер микросервисов"
                    technology "Kubernetes"
                    tags "Deployment: Kubernetes"
                    properties {
                        "Network" "10.10.20.0/24"
                        "Role" "ACTIVE"
                    }

                    wl_active_gateway = deploymentNode "api-gateway workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "4"
                        properties {
                            "IP:port" "10.10.20.10:8443"
                            "Replicas" "4"
                        }
                        ci_active_gateway = containerInstance cont_apiGateway active_group
                    }

                    wl_active_restaurant = deploymentNode "restaurant-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "2"
                        properties {
                            "IP:port" "10.10.20.11:8080"
                            "Replicas" "2"
                        }
                        ci_active_restaurant = containerInstance cont_restaurantApi active_group
                    }

                    wl_active_menu = deploymentNode "menu-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "3"
                        properties {
                            "IP:port" "10.10.20.12:8080"
                            "Replicas" "3"
                        }
                        ci_active_menu = containerInstance cont_menuApi active_group
                    }

                    wl_active_loyalty = deploymentNode "loyalty-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "2"
                        properties {
                            "IP:port" "10.10.20.13:8080"
                            "Replicas" "2"
                        }
                        ci_active_loyalty = containerInstance cont_loyaltyApi active_group
                    }

                    wl_active_orders = deploymentNode "orders-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "4"
                        properties {
                            "IP:port" "10.10.20.14:8080"
                            "Replicas" "4"
                        }
                        ci_active_orders = containerInstance cont_ordersApi active_group
                    }

                    wl_active_payments = deploymentNode "payment-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "3"
                        properties {
                            "IP:port" "10.10.20.15:8080"
                            "Replicas" "3"
                        }
                        ci_active_payments = containerInstance cont_paymentsApi active_group
                    }

                    wl_active_delivery = deploymentNode "delivery-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "3"
                        properties {
                            "IP:port" "10.10.20.16:8080"
                            "Replicas" "3"
                        }
                        ci_active_delivery = containerInstance cont_deliveryApi active_group
                    }

                    wl_active_auth = deploymentNode "auth-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "3"
                        properties {
                            "IP:port" "10.10.20.17:8080"
                            "Replicas" "3"
                        }
                        ci_active_auth = containerInstance cont_authApi active_group
                    }

                    wl_active_notification = deploymentNode "notification-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "2"
                        properties {
                            "IP:port" "10.10.20.18:8080"
                            "Replicas" "2"
                        }
                        ci_active_notification = containerInstance cont_notificationApi active_group
                    }
                }

                db_layer_active = deploymentNode "Базы данных — PRIMARY" {
                    description "Отдельные виртуальные машины БД в активном ЦОД"
                    technology "Virtual Machines"
                    tags "Deployment: Database VM"
                    properties {
                        "Network" "10.10.30.0/24"
                    }

                    vm_active_restaurant_db = deploymentNode "VM restaurant-db PRIMARY" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.10.30.11:5432"
                            "Role" "PRIMARY"
                        }
                        ci_active_restaurant_db = containerInstance db_restaurantDb active_group
                    }

                    vm_active_menu_db = deploymentNode "VM menu-db PRIMARY" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.10.30.12:5432"
                            "Role" "PRIMARY"
                        }
                        ci_active_menu_db = containerInstance db_menuDb active_group
                    }

                    vm_active_loyalty_db = deploymentNode "VM loyalty-db PRIMARY" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.10.30.13:5432"
                            "Role" "PRIMARY"
                        }
                        ci_active_loyalty_db = containerInstance db_loyaltyDb active_group
                    }

                    vm_active_orders_db = deploymentNode "VM orders-db PRIMARY" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.10.30.14:5432"
                            "Role" "PRIMARY"
                        }
                        ci_active_orders_db = containerInstance db_ordersDb active_group
                    }

                    vm_active_payments_db = deploymentNode "VM payment-db PRIMARY" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.10.30.15:5432"
                            "Role" "PRIMARY"
                        }
                        ci_active_payments_db = containerInstance db_paymentsDb active_group
                    }

                    vm_active_delivery_db = deploymentNode "VM delivery-db PRIMARY" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.10.30.16:5432"
                            "Role" "PRIMARY"
                        }
                        ci_active_delivery_db = containerInstance db_deliveryDb active_group
                    }

                    vm_active_auth_db = deploymentNode "VM auth-db PRIMARY" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.10.30.17:5432"
                            "Role" "PRIMARY"
                        }
                        ci_active_auth_db = containerInstance db_authDb active_group
                    }

                    vm_active_notification_db = deploymentNode "VM notification-db PRIMARY" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.10.30.18:5432"
                            "Role" "PRIMARY"
                        }
                        ci_active_notification_db = containerInstance db_notificationDb active_group
                    }

                    vm_active_delivery_redis = deploymentNode "VM delivery-Redis PRIMARY" {
                        technology "VM, Redis"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.10.30.19:6379"
                            "Role" "PRIMARY"
                        }
                        ci_active_delivery_redis = containerInstance db_deliveryRedis active_group
                    }
                }

                kafka_active = deploymentNode "Kafka Cluster — ACTIVE" {
                    description "Основной Kafka-кластер"
                    technology "Apache Kafka"
                    tags "Deployment: Kafka Cluster"
                    properties {
                        "Bootstrap IP:port" "10.10.40.10:9092"
                        "Broker 1" "10.10.40.11:9092"
                        "Broker 2" "10.10.40.12:9092"
                        "Broker 3" "10.10.40.13:9092"
                    }

                    kafka_brokers_active = deploymentNode "Kafka brokers" {
                        description "Три брокера Kafka в ЦОД-1"
                        technology "Apache Kafka Broker"
                        tags "Deployment: Kafka Broker"
                        instances "3"
                        properties {
                            "IP:port" "10.10.40.11:9092, 10.10.40.12:9092, 10.10.40.13:9092"
                            "Instances" "3"
                        }
                        ci_active_kafka = containerInstance cont_broker active_group {
                            tags "Deployment: Kafka Instance"
                        }
                    }
                }
            }

            dc_passive = deploymentNode "ЦОД-2 — PASSIVE" {
                description "Резервный ЦОД; warm standby"
                technology "Data Center"
                tags "Deployment: Passive DC"
                properties {
                    "Address space" "10.20.0.0/16"
                    "Role" "PASSIVE / warm standby"
                }

                edge_passive = deploymentNode "Пограничная зона ЦОД-2" {
                    description "Резервная цепочка входящего трафика"
                    technology "Edge Security"
                    tags "Deployment: Edge"
                    properties {
                        "Network" "10.20.10.0/24"
                    }

                    anti_ddos_passive = infrastructureNode "Anti-DDoS L3/L4" {
                        description "Резервная L3/L4 защита"
                        technology "Anti-DDoS L3/L4"
                        tags "Deployment: Edge Component"
                        properties {
                            "IP:port" "10.20.10.10:443"
                        }
                    }

                    waf_passive = infrastructureNode "WAF L7" {
                        description "Резервный WAF L7"
                        technology "Web Application Firewall"
                        tags "Deployment: Edge Component"
                        properties {
                            "IP:port" "10.20.10.20:443"
                        }
                    }

                    lb_passive = infrastructureNode "Load Balancer" {
                        description "Резервный балансировщик; TLS-терминация"
                        technology "L7 Load Balancer, TLS termination"
                        tags "Deployment: Edge Component"
                        properties {
                            "IP:port" "10.20.10.30:443"
                            "TLS" "termination"
                        }
                    }
                }

                k8s_passive = deploymentNode "Kubernetes — PASSIVE" {
                    description "Резервный Kubernetes-кластер; warm standby"
                    technology "Kubernetes"
                    tags "Deployment: Kubernetes"
                    properties {
                        "Network" "10.20.20.0/24"
                        "Role" "PASSIVE / warm standby"
                    }

                    wl_passive_gateway = deploymentNode "api-gateway workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "1"
                        properties {
                            "IP:port" "10.20.20.10:8443"
                            "Replicas" "1"
                        }
                        ci_passive_gateway = containerInstance cont_apiGateway passive_group
                    }

                    wl_passive_restaurant = deploymentNode "restaurant-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "1"
                        properties {
                            "IP:port" "10.20.20.11:8080"
                            "Replicas" "1"
                        }
                        ci_passive_restaurant = containerInstance cont_restaurantApi passive_group
                    }

                    wl_passive_menu = deploymentNode "menu-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "1"
                        properties {
                            "IP:port" "10.20.20.12:8080"
                            "Replicas" "1"
                        }
                        ci_passive_menu = containerInstance cont_menuApi passive_group
                    }

                    wl_passive_loyalty = deploymentNode "loyalty-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "1"
                        properties {
                            "IP:port" "10.20.20.13:8080"
                            "Replicas" "1"
                        }
                        ci_passive_loyalty = containerInstance cont_loyaltyApi passive_group
                    }

                    wl_passive_orders = deploymentNode "orders-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "1"
                        properties {
                            "IP:port" "10.20.20.14:8080"
                            "Replicas" "1"
                        }
                        ci_passive_orders = containerInstance cont_ordersApi passive_group
                    }

                    wl_passive_payments = deploymentNode "payment-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "1"
                        properties {
                            "IP:port" "10.20.20.15:8080"
                            "Replicas" "1"
                        }
                        ci_passive_payments = containerInstance cont_paymentsApi passive_group
                    }

                    wl_passive_delivery = deploymentNode "delivery-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "1"
                        properties {
                            "IP:port" "10.20.20.16:8080"
                            "Replicas" "1"
                        }
                        ci_passive_delivery = containerInstance cont_deliveryApi passive_group
                    }

                    wl_passive_auth = deploymentNode "auth-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "1"
                        properties {
                            "IP:port" "10.20.20.17:8080"
                            "Replicas" "1"
                        }
                        ci_passive_auth = containerInstance cont_authApi passive_group
                    }

                    wl_passive_notification = deploymentNode "notification-service workload" {
                        technology "Kubernetes Deployment + Service"
                        tags "Deployment: Workload"
                        instances "1"
                        properties {
                            "IP:port" "10.20.20.18:8080"
                            "Replicas" "1"
                        }
                        ci_passive_notification = containerInstance cont_notificationApi passive_group
                    }
                }

                db_layer_passive = deploymentNode "Базы данных — REPLICA" {
                    description "Отдельные виртуальные машины реплик БД в резервном ЦОД"
                    technology "Virtual Machines"
                    tags "Deployment: Database VM"
                    properties {
                        "Network" "10.20.30.0/24"
                    }

                    vm_passive_restaurant_db = deploymentNode "VM restaurant-db REPLICA" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.20.30.11:5432"
                            "Role" "REPLICA"
                        }
                        ci_passive_restaurant_db = containerInstance db_restaurantDb passive_group
                    }

                    vm_passive_menu_db = deploymentNode "VM menu-db REPLICA" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.20.30.12:5432"
                            "Role" "REPLICA"
                        }
                        ci_passive_menu_db = containerInstance db_menuDb passive_group
                    }

                    vm_passive_loyalty_db = deploymentNode "VM loyalty-db REPLICA" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.20.30.13:5432"
                            "Role" "REPLICA"
                        }
                        ci_passive_loyalty_db = containerInstance db_loyaltyDb passive_group
                    }

                    vm_passive_orders_db = deploymentNode "VM orders-db REPLICA" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.20.30.14:5432"
                            "Role" "REPLICA"
                        }
                        ci_passive_orders_db = containerInstance db_ordersDb passive_group
                    }

                    vm_passive_payments_db = deploymentNode "VM payment-db REPLICA" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.20.30.15:5432"
                            "Role" "REPLICA"
                        }
                        ci_passive_payments_db = containerInstance db_paymentsDb passive_group
                    }

                    vm_passive_delivery_db = deploymentNode "VM delivery-db REPLICA" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.20.30.16:5432"
                            "Role" "REPLICA"
                        }
                        ci_passive_delivery_db = containerInstance db_deliveryDb passive_group
                    }

                    vm_passive_auth_db = deploymentNode "VM auth-db REPLICA" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.20.30.17:5432"
                            "Role" "REPLICA"
                        }
                        ci_passive_auth_db = containerInstance db_authDb passive_group
                    }

                    vm_passive_notification_db = deploymentNode "VM notification-db REPLICA" {
                        technology "VM, PostgreSQL"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.20.30.18:5432"
                            "Role" "REPLICA"
                        }
                        ci_passive_notification_db = containerInstance db_notificationDb passive_group
                    }

                    vm_passive_delivery_redis = deploymentNode "VM delivery-Redis REPLICA" {
                        technology "VM, Redis"
                        tags "Deployment: Database VM"
                        properties {
                            "IP:port" "10.20.30.19:6379"
                            "Role" "REPLICA"
                        }
                        ci_passive_delivery_redis = containerInstance db_deliveryRedis passive_group
                    }
                }

                kafka_passive = deploymentNode "Kafka Cluster — PASSIVE" {
                    description "Резервный Kafka-кластер"
                    technology "Apache Kafka"
                    tags "Deployment: Kafka Cluster"
                    properties {
                        "Bootstrap IP:port" "10.20.40.10:9092"
                        "Broker 1" "10.20.40.11:9092"
                        "Broker 2" "10.20.40.12:9092"
                        "Broker 3" "10.20.40.13:9092"
                    }

                    kafka_brokers_passive = deploymentNode "Kafka brokers" {
                        description "Три брокера Kafka в ЦОД-2"
                        technology "Apache Kafka Broker"
                        tags "Deployment: Kafka Broker"
                        instances "3"
                        properties {
                            "IP:port" "10.20.40.11:9092, 10.20.40.12:9092, 10.20.40.13:9092"
                            "Instances" "3"
                        }
                        ci_passive_kafka = containerInstance cont_broker passive_group {
                            tags "Deployment: Kafka Instance"
                        }
                    }
                }
            }

            mirrormaker2 = deploymentNode "MirrorMaker 2" {
                description "МежЦОДовая репликация Kafka-топиков из active в passive"
                technology "Kafka Connect / MirrorMaker 2"
                tags "Deployment: MirrorMaker"
                instances "1"
                properties {
                    "IP:port" "10.10.40.50:8083"
                    "Source Kafka" "10.10.40.10:9092"
                    "Target Kafka" "10.20.40.10:9092"
                }
            }

            external_systems = deploymentNode "Внешние системы" {
                description "Внешние системы; штатные серверные интеграции выполняются из active-ЦОД, после failover — из passive-ЦОД; карты используются client-side"
                technology "External Systems"
                tags "Deployment: External"

                ext_payment_gateway = softwareSystemInstance sys_paymentGateway active_group {
                    tags "Deployment: External System"
                    properties {
                        "IP:port" "198.51.100.10:443"
                    }
                }

                ext_fcm = softwareSystemInstance sys_FCM active_group,client_group {
                    tags "Deployment: External System"
                    properties {
                        "IP:port" "198.51.100.20:443"
                    }
                }

                ext_apple = softwareSystemInstance sys_apple active_group,client_group {
                    tags "Deployment: External System"
                    properties {
                        "IP:port" "198.51.100.30:443"
                    }
                }

                ext_huawei = softwareSystemInstance sys_huawei active_group,client_group {
                    tags "Deployment: External System"
                    properties {
                        "IP:port" "198.51.100.40:443"
                    }
                }

                ext_pos = softwareSystemInstance sys_posSystem active_group {
                    tags "Deployment: External System"
                    properties {
                        "IP:port" "192.0.2.10:443"
                    }
                }

                ext_maps = softwareSystemInstance sys_maps client_group {
                    tags "Deployment: External System"
                    properties {
                        "IP:port" "198.51.100.50:443"
                        "Integration" "client-side; no server-side DC flow"
                    }
                }

                ext_delivery = softwareSystemInstance sys_deliverySystem active_group {
                    tags "Deployment: External System"
                    properties {
                        "IP:port" "192.0.2.20:443"
                    }
                }

                ext_production = softwareSystemInstance sys_orderProductionSystem active_group {
                    tags "Deployment: External System"
                    properties {
                        "IP:port" "192.0.2.30:9092"
                    }
                }
            }

            rel_depl_43 = dns_gslb -> anti_ddos_active "Основной маршрут в ЦОД-1" "HTTPS / 10.10.10.10:443" {
                tags "Deployment: Traffic"
            }
            rel_depl_44 = dns_gslb -> anti_ddos_passive "Failover-маршрут в ЦОД-2" "HTTPS / 10.20.10.10:443" {
                tags "Deployment: Failover"
            }
            rel_depl_45 = anti_ddos_active -> waf_active "Передает очищенный трафик" "HTTPS / 10.10.10.20:443" {
                tags "Deployment: Traffic"
            }
            rel_depl_46 = waf_active -> lb_active "Передает разрешенный L7-трафик" "HTTPS / 10.10.10.30:443" {
                tags "Deployment: Traffic"
            }
            rel_depl_47 = lb_active -> ci_active_gateway "TLS-терминация и балансировка на api-gateway" "HTTPS / 10.10.20.10:8443" {
                tags "Deployment: Traffic"
            }
            rel_depl_48 = anti_ddos_passive -> waf_passive "Передает очищенный трафик при failover" "HTTPS / 10.20.10.20:443" {
                tags "Deployment: Failover"
            }
            rel_depl_49 = waf_passive -> lb_passive "Передает разрешенный L7-трафик при failover" "HTTPS / 10.20.10.30:443" {
                tags "Deployment: Failover"
            }
            rel_depl_50 = lb_passive -> ci_passive_gateway "TLS-терминация и балансировка на standby api-gateway" "HTTPS / 10.20.20.10:8443" {
                tags "Deployment: Failover"
            }

            rel_depl_51 = vm_active_restaurant_db -> vm_passive_restaurant_db "Потоковая репликация restaurant-db" "PostgreSQL streaming replication / 10.10.30.11:5432 -> 10.20.30.11:5432" {
                tags "Deployment: Replication"
            }
            rel_depl_52 = vm_active_menu_db -> vm_passive_menu_db "Потоковая репликация menu-db" "PostgreSQL streaming replication / 10.10.30.12:5432 -> 10.20.30.12:5432" {
                tags "Deployment: Replication"
            }
            rel_depl_53 = vm_active_loyalty_db -> vm_passive_loyalty_db "Потоковая репликация loyalty-db" "PostgreSQL streaming replication / 10.10.30.13:5432 -> 10.20.30.13:5432" {
                tags "Deployment: Replication"
            }
            rel_depl_54 = vm_active_orders_db -> vm_passive_orders_db "Потоковая репликация orders-db" "PostgreSQL streaming replication / 10.10.30.14:5432 -> 10.20.30.14:5432" {
                tags "Deployment: Replication"
            }
            rel_depl_55 = vm_active_payments_db -> vm_passive_payments_db "Потоковая репликация payment-db" "PostgreSQL streaming replication / 10.10.30.15:5432 -> 10.20.30.15:5432" {
                tags "Deployment: Replication"
            }
            rel_depl_56 = vm_active_delivery_db -> vm_passive_delivery_db "Потоковая репликация delivery-db" "PostgreSQL streaming replication / 10.10.30.16:5432 -> 10.20.30.16:5432" {
                tags "Deployment: Replication"
            }
            rel_depl_57 = vm_active_auth_db -> vm_passive_auth_db "Потоковая репликация auth-db" "PostgreSQL streaming replication / 10.10.30.17:5432 -> 10.20.30.17:5432" {
                tags "Deployment: Replication"
            }
            rel_depl_58 = vm_active_notification_db -> vm_passive_notification_db "Потоковая репликация notification-db" "PostgreSQL streaming replication / 10.10.30.18:5432 -> 10.20.30.18:5432" {
                tags "Deployment: Replication"
            }
            rel_depl_59 = vm_active_delivery_redis -> vm_passive_delivery_redis "Асинхронная репликация delivery-Redis" "Redis asynchronous replication / 10.10.30.19:6379 -> 10.20.30.19:6379" {
                tags "Deployment: Replication"
            }

            rel_depl_60 = kafka_active -> mirrormaker2 "Репликация Kafka-топиков из active" "Kafka / 10.10.40.10:9092 -> MirrorMaker 2 10.10.40.50:8083" {
                tags "Deployment: Replication"
            }
            rel_depl_61 = mirrormaker2 -> kafka_passive "Запись реплицированных Kafka-топиков в passive" "Kafka / MirrorMaker 2 10.10.40.50:8083 -> 10.20.40.10:9092" {
                tags "Deployment: Replication"
            }

            rel_depl_62 = ci_client_apple -> dns_gslb "Разрешает активный endpoint и инициирует API-трафик" "DNS 10.10.1.10:53 / 10.20.1.10:53; HTTPS 10.10.10.10:443 / 10.20.10.10:443" {
                tags "Deployment: Traffic"
            }
            rel_depl_63 = ci_client_android -> dns_gslb "Разрешает активный endpoint и инициирует API-трафик" "DNS 10.10.1.10:53 / 10.20.1.10:53; HTTPS 10.10.10.10:443 / 10.20.10.10:443" {
                tags "Deployment: Traffic"
            }
            rel_depl_64 = ci_client_web -> dns_gslb "Разрешает активный endpoint и инициирует API-трафик" "DNS 10.10.1.10:53 / 10.20.1.10:53; HTTPS 10.10.10.10:443 / 10.20.10.10:443" {
                tags "Deployment: Traffic"
            }
            rel_depl_65 = ci_client_web_staff -> dns_gslb "Разрешает активный endpoint и инициирует API-трафик" "DNS 10.10.1.10:53 / 10.20.1.10:53; HTTPS 10.10.10.10:443 / 10.20.10.10:443" {
                tags "Deployment: Traffic"
            }

            rel_depl_66 = dc_passive -> external_systems "Исходящие интеграции после переключения ЦОД-2 в ACTIVE" "HTTPS -> 198.51.100.10:443, 198.51.100.20:443, 198.51.100.30:443, 198.51.100.40:443, 192.0.2.10:443, 192.0.2.20:443; Kafka -> 192.0.2.30:9092" {
                tags "Deployment: Failover"
            }
            rel_depl_67 = external_systems -> dc_passive "Callbacks/webhooks после переключения ЦОД-2 в ACTIVE" "HTTPS/Webhook -> payment-service 10.20.20.15:8080, delivery-service 10.20.20.16:8080; Kafka -> 10.20.40.10:9092" {
                tags "Deployment: Failover"
            }
        }

    }

    views {
        theme default
        systemLandscape {
            include *
        }
        container sys_orderSystem {
            include *
            exclude rel_depl_02
            exclude rel_depl_05 rel_depl_06 rel_depl_07 rel_depl_08
            exclude rel_depl_09 rel_depl_10 rel_depl_11 rel_depl_12
            exclude rel_depl_13 rel_depl_14 rel_depl_15 rel_depl_16
            exclude rel_depl_17 rel_depl_18 rel_depl_19 rel_depl_20
            exclude rel_depl_21
            exclude rel_depl_25 rel_depl_26 rel_depl_27 rel_depl_28
            exclude rel_depl_29 rel_depl_30 rel_depl_31 rel_depl_32
            exclude rel_depl_33 rel_depl_34 rel_depl_35 rel_depl_36
            exclude rel_depl_37 rel_depl_38 rel_depl_39 rel_depl_40
            exclude rel_depl_41 rel_depl_42
            //exclude rel_depl_01 rel_depl_03 rel_depl_22 rel_depl_23 rel_depl_24 rel_depl_04
        }
        deployment * production "ProductionDeployment" {
            title "Production Deployment — Active/Passive"
            description "Два ЦОД active-passive: клиентские runtime, Kubernetes, отдельные VM БД, Kafka, пограничная зона и failover внешних интеграций"
            include *
            include "element.type==SoftwareSystemInstance"
            exclude rel_con_1 rel_con_2 rel_con_3 rel_con_4
            exclude rel_con_5 rel_con_6 rel_con_7 rel_con_8
            exclude rel_con_9 rel_con_10 rel_con_11 rel_con_12
            exclude rel_con_13 rel_con_14 rel_con_15 rel_con_16
            exclude rel_con_17 rel_con_18 rel_con_19 rel_con_20
            exclude rel_con_21 rel_con_22 rel_con_23 rel_con_24
            exclude rel_con_25 rel_con_26 rel_con_27 rel_con_28
            exclude rel_con_29 rel_con_30 rel_con_31 rel_con_32
            exclude rel_con_33 rel_con_34 rel_con_35 rel_con_36
            exclude rel_con_37 rel_con_38 rel_con_39 rel_con_40
            exclude rel_con_41 rel_con_42 rel_con_43 rel_con_44
            exclude rel_con_45 rel_con_46 rel_con_47 rel_con_48
            exclude rel_con_49 rel_con_50 rel_con_51 rel_con_52
            exclude rel_con_53 rel_con_54 rel_con_55 rel_con_56
            exclude rel_con_57 rel_con_58 rel_con_59 rel_con_60
            exclude rel_con_61 rel_con_62 rel_con_63 rel_con_64
            exclude rel_con_65 rel_con_66 rel_con_67
        }
        styles {

            element "Person: Client" {
                background #8fbc8f
                color #000000
                shape Person
                description true
            }
            element "Person: Employee" {
                background #87cefa
                color #000000
                shape Person
                description true
            }
            element "Person: Partner" {
                background #d3d3d3
                color #000000
                shape Person
                description true
            }
            element "Context: Product" {
                background #87cefa
                color #000000
                shape Box
                description true
            }
            element "Context: External" {
                background #c0c0c0
                color #000000
                shape Box
                description true
            }
            element "Context: Common" {
                background #b0c4de
                color #000000
                shape Box
                description true
            }
            element "Container: Backend Service" {
                background #87cefa
                color #000000
                shape Hexagon
                description true
            }
            element "Container: Database" {
                background #87cefa
                color #000000
                shape Cylinder
                description true
            }

            element "Container: Message Broker" {
                background #87cefa
                color #000000
                shape Pipe
                width 3500
                height 200
                description true
            }
            element "Container_vertically: Message Broker" {
                background #87cefa
                color #000000
                shape Cylinder
                width 200
                height 2000
                description true
            }
            element "Container: Web GUI" {
                background #87cefa
                color #000000
                shape WebBrowser
                description true
            }
            element "Container: Mobile GUI" {
                background #87cefa
                color #000000
                shape MobileDevicePortrait
                description true

            }
            element "Container: Target" {
                background #008080
                color #ffffff
            }
            element "Container: Deprecated" {
                background #666633
                color #c0c0c0
            }
            element "Container: Abstract" {
                background #c0c0c0
                color #000000
                shape Folder
                opacity 50
            }
            relationship "Relation: Based On" {
                color #a9a9a9
                style Solid
                routing Direct
                opacity 50
            }
            relationship "Relation: Deleted" {
                color #ff0000
            }
            relationship "Relation: Added" {
                color #008000
            }
            relationship "Relation: Deprecated" {
                color #666633
            }
            relationship "Relation: Target" {
                color #008080
            }
            relationship "Relation: Uses" {
                color #FFFFFF
                style Dashed
                routing Direct
            }
            relationship "Relation: Synchronous" {
                color #FFFFFF
                style Solid
                routing Direct
            }
            relationship "Relation: Asynchronous" {
                color #FFFFFF
                style Dashed
                routing Direct
            }
            relationship "Relation: Interacts" {
                color #808080
                style Dashed
                routing Direct

            }
            element "Deployment: Client Zone" {
                background #37474f
                color #ffffff
                border dashed
            }
            element "Deployment: Client Device" {
                background #cfd8dc
                color #000000
                shape Box
            }
            element "Deployment: Active DC" {
                background #2e7d32
                color #ffffff
                stroke #1b5e20
                strokeWidth 3
            }
            element "Deployment: Passive DC" {
                background #616161
                color #ffffff
                stroke #424242
                strokeWidth 3
                border dashed
            }
            element "Deployment: Kubernetes" {
                background #326ce5
                color #ffffff
                stroke #1e4fa3
            }
            element "Deployment: Workload" {
                background #90caf9
                color #000000
                shape Box
            }
            element "Deployment: Database VM" {
                background #80cbc4
                color #000000
                shape Box
            }
            element "Deployment: Kafka Cluster" {
                background #ffb74d
                color #000000
                shape Box
            }
            element "Deployment: Kafka Broker" {
                background #ffe0b2
                color #000000
                shape Box
            }
            element "Deployment: Kafka Instance" {
                background #ffe0b2
                color #000000
                shape Box
                width 300
                height 180
            }
            element "Deployment: MirrorMaker" {
                background #ce93d8
                color #000000
                shape Box
            }
            element "Deployment: Edge" {
                background #455a64
                color #ffffff
            }
            element "Deployment: Edge Component" {
                background #78909c
                color #ffffff
                shape Box
            }
            element "Deployment: External" {
                background #9e9e9e
                color #000000
                border dashed
            }
            element "Deployment: External System" {
                background #e0e0e0
                color #000000
                shape Box
            }
            relationship "Deployment: Traffic" {
                color #1976d2
                style Solid
                routing Direct
            }
            relationship "Deployment: Failover" {
                color #d32f2f
                style Dashed
                routing Direct
                thickness 3
            }
            relationship "Deployment: Replication" {
                color #38bdf8
                style Dashed
                routing Direct
                thickness 3
            }
            relationship "Deployment: External Integration" {
                color #455a64
                style Solid
                routing Direct
            }
        }
    }
}
