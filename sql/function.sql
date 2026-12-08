CREATE SEQUENCE seq_employee_id START WITH 100 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_car_id      START WITH 100 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_services_id START WITH 100 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_status_id   START WITH 100 INCREMENT BY 1 NOCACHE;

CREATE OR REPLACE PACKAGE pkg_autoservice AS

    FUNCTION get_new_client_id RETURN NUMBER;

    PROCEDURE add_client(
        p_name          IN VARCHAR2,
        p_surname       IN VARCHAR2,
        p_service_name  IN VARCHAR2,
        p_phone_number  IN VARCHAR2,
        p_email         IN VARCHAR2,
        p_car_id        IN NUMBER
    );

    PROCEDURE add_employee(
        p_name            IN VARCHAR2,
        p_surname         IN VARCHAR2,
        p_specialization  IN VARCHAR2,
        p_phone_number    IN VARCHAR2,
        p_email           IN VARCHAR2,
        p_status_id       IN NUMBER
    );

    PROCEDURE add_car(
        p_st_number       IN VARCHAR2,
        p_year_of_release IN DATE,
        p_color           IN VARCHAR2
    );

    PROCEDURE add_service(
        p_service_name IN VARCHAR2
    );

    PROCEDURE add_status(
        p_status IN VARCHAR2
    );

    PROCEDURE add_order(
        p_client_id   IN NUMBER,
        p_service_id  IN NUMBER,
        p_employee_id IN NUMBER,
        p_car_id      IN NUMBER
    );

END pkg_autoservice;


CREATE OR REPLACE PACKAGE BODY pkg_autoservice AS

    FUNCTION get_new_client_id RETURN NUMBER IS
        v_new_id NUMBER;
    BEGIN
        SELECT NVL(MAX(client_id), 0) + 1
        INTO v_new_id
        FROM client;

        RETURN v_new_id;
    END get_new_client_id;

    PROCEDURE add_client(
        p_name          IN VARCHAR2,
        p_surname       IN VARCHAR2,
        p_service_name  IN VARCHAR2,
        p_phone_number  IN VARCHAR2,
        p_email         IN VARCHAR2,
        p_car_id        IN NUMBER
    ) IS
    BEGIN
        INSERT INTO client (
            client_id,
            name,
            surname,
            service_name,
            phone_number,
            email,
            car_id
        )
        VALUES (
            get_new_client_id,
            p_name,
            p_surname,
            p_service_name,
            p_phone_number,
            p_email,
            p_car_id
        );
    END add_client;

    PROCEDURE add_employee(
        p_name            IN VARCHAR2,
        p_surname         IN VARCHAR2,
        p_specialization  IN VARCHAR2,
        p_phone_number    IN VARCHAR2,
        p_email           IN VARCHAR2,
        p_status_id       IN NUMBER
    ) IS
    BEGIN
        INSERT INTO employee (
            employee_id,
            name,
            surname,
            specialization,
            phone_number,
            email,
            status_id
        )
        VALUES (
            seq_employee_id.NEXTVAL,
            p_name,
            p_surname,
            p_specialization,
            p_phone_number,
            p_email,
            p_status_id
        );
    END add_employee;

    PROCEDURE add_car(
        p_st_number       IN VARCHAR2,
        p_year_of_release IN DATE,
        p_color           IN VARCHAR2
    ) IS
    BEGIN
        INSERT INTO car (
            car_id,
            st_number,
            year_of_release,
            color
        )
        VALUES (
            seq_car_id.NEXTVAL,
            p_st_number,
            p_year_of_release,
            p_color
        );
    END add_car;

    PROCEDURE add_service(
        p_service_name IN VARCHAR2
    ) IS
    BEGIN
        INSERT INTO services (
            service_id,
            service_name
        )
        VALUES (
            seq_services_id.NEXTVAL,
            p_service_name
        );
    END add_service;

    PROCEDURE add_status(
        p_status IN VARCHAR2
    ) IS
    BEGIN
        INSERT INTO status (
            status_id,
            status
        )
        VALUES (
            seq_status_id.NEXTVAL,
            p_status
        );
    END add_status;

    PROCEDURE add_order(
        p_client_id   IN NUMBER,
        p_service_id  IN NUMBER,
        p_employee_id IN NUMBER,
        p_car_id      IN NUMBER
    ) IS
    BEGIN
        INSERT INTO orders (
            client_id,
            service_id,
            employee_id,
            car_id
        )
        VALUES (
            p_client_id,
            p_service_id,
            p_employee_id,
            p_car_id
        );
    END add_order;

END pkg_autoservice;

CREATE OR REPLACE VIEW v_client_info AS
SELECT
    c.client_id,
    c.name          AS client_name,
    c.surname       AS client_surname,
    c.service_name  AS client_service_name,
    c.phone_number  AS client_phone,
    c.email         AS client_email,
    car.car_id,
    car.st_number,
    car.year_of_release,
    car.color,
    o.employee_id,
    e.name          AS employee_name,
    e.surname       AS employee_surname,
    e.specialization,
    o.service_id,
    s.service_name  AS service_name,
    st.status
FROM client c
LEFT JOIN car car
    ON car.car_id = c.car_id
LEFT JOIN orders o
    ON o.client_id = c.client_id
LEFT JOIN employee e
    ON e.employee_id = o.employee_id
LEFT JOIN services s
    ON s.service_id = o.service_id
LEFT JOIN status st
    ON st.status_id = e.status_id;

BEGIN
    pkg_autoservice.add_client(
        'Иван',
        'Иванов',
        'Диагностика',
        '+79990000000',
        'ivan@mail.ru',
        1
    );

    pkg_autoservice.add_employee(
        'Пётр',
        'Петров',
        'Механик',
        '+79991111111',
        'petr@mail.ru',
        2
    );

    pkg_autoservice.add_car(
        'a123bc',
        TO_DATE('01.01.2020', 'DD.MM.YYYY'),
        'black'
    );

    pkg_autoservice.add_service('Диагностика');
    pkg_autoservice.add_status('Отпуск');

    pkg_autoservice.add_order(1, 1, 1, 1);

    COMMIT;
END; 
CREATE OR REPLACE PROCEDURE gen_all_data AS
    v_client_id  NUMBER;
    v_car_id     NUMBER;
    v_emp_id     NUMBER;
BEGIN
    FOR i IN 1..200 LOOP
        pkg_autoservice.add_car(
            'A' || LPAD(TO_CHAR(i), 6, '0'),
            DATE '2000-01-01' + i * 30,
            CASE MOD(i, 5)
                WHEN 0 THEN 'red'
                WHEN 1 THEN 'blue'
                WHEN 2 THEN 'green'
                WHEN 3 THEN 'black'
                ELSE 'white'
            END
        );
    END LOOP;

    FOR i IN 1..20 LOOP
        pkg_autoservice.add_employee(
            'Сотрудник' || i,
            'ФамилияСотр' || i,
            CASE MOD(i, 4)
                WHEN 0 THEN 'Механик'
                WHEN 1 THEN 'Детейлер'
                WHEN 2 THEN 'Кузовщик'
                ELSE 'Тюнер'
            END,
            '+78' || LPAD(TO_CHAR(i), 9, '0'),
            'emp' || i || '@mail.ru',
            MOD(i, 2) + 1
        );
    END LOOP;

    FOR i IN 1..200 LOOP
        SELECT car_id INTO v_car_id
        FROM car
        WHERE st_number = 'A' || LPAD(TO_CHAR(i), 6, '0');

        pkg_autoservice.add_client(
            'Клиент' || i,
            'ФамилияКлиента' || i,
            'Диагностика',
            '+79' || LPAD(TO_CHAR(i), 9, '0'),
            'client' || i || '@mail.ru',
            v_car_id
        );
    END LOOP;
    FOR i IN 1..1000 LOOP
        SELECT client_id INTO v_client_id
        FROM client
        WHERE email = 'client' || (MOD(i-1, 200) + 1) || '@mail.ru';

        SELECT car_id INTO v_car_id
        FROM client
        WHERE client_id = v_client_id;

        SELECT employee_id INTO v_emp_id
        FROM employee
        WHERE email = 'emp' || (MOD(i-1, 20) + 1) || '@mail.ru';

        pkg_autoservice.add_order(
            v_client_id,
            FLOOR((i-1)/200) + 1,
            v_emp_id,
            v_car_id
        );
    END LOOP;
    COMMIT;
END gen_all_data;

BEGIN
    gen_all_data;
END;
COMMIT;
SELECT COUNT(*) AS clients_count   FROM client;
SELECT COUNT(*) AS employees_count FROM employee;
SELECT COUNT(*) AS cars_count      FROM car;
SELECT COUNT(*) AS orders_count    FROM orders;
SELECT * FROM v_client_info;