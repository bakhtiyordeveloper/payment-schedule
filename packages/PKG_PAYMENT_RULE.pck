CREATE OR REPLACE PACKAGE PKG_PAYMENT_RULE
AS

    PROCEDURE CREATE_RULE
    (
        p_cl_acc       IN VARCHAR2,
        p_co_acc       IN VARCHAR2,
        p_sum_percent  IN NUMBER,
        p_pay_type     IN NUMBER,
        p_pay_date     IN DATE DEFAULT NULL,
        p_pay_day_num  IN NUMBER DEFAULT NULL,
        p_pay_time     IN VARCHAR2
    );

    PROCEDURE UPDATE_RULE
    (
        p_id           IN NUMBER,
        p_cl_acc       IN VARCHAR2,
        p_co_acc       IN VARCHAR2,
        p_sum_percent  IN NUMBER,
        p_pay_type     IN NUMBER,
        p_pay_date     IN DATE DEFAULT NULL,
        p_pay_day_num  IN NUMBER DEFAULT NULL,
        p_pay_time     IN VARCHAR2,
        p_status       IN NUMBER
    );

    PROCEDURE DELETE_RULE
    (
        p_id IN NUMBER
    );

    FUNCTION GET_RULE
    (
        p_id IN NUMBER
    ) RETURN SYS_REFCURSOR;

END PKG_PAYMENT_RULE;
/
CREATE OR REPLACE PACKAGE BODY PKG_PAYMENT_RULE
AS

    -- private validation
    PROCEDURE validate_input
    (
        p_cl_acc       VARCHAR2,
        p_co_acc       VARCHAR2,
        p_sum_percent  NUMBER,
        p_pay_type     NUMBER,
        p_pay_time     VARCHAR2
    )
    IS
    BEGIN

        IF p_cl_acc IS NULL OR LENGTH(p_cl_acc) <> 20 THEN
            RAISE_APPLICATION_ERROR(-20001, 'Invalid CL_ACC');
        END IF;

        IF p_co_acc IS NULL OR LENGTH(p_co_acc) <> 20 THEN
            RAISE_APPLICATION_ERROR(-20002, 'Invalid CO_ACC');
        END IF;

        IF p_sum_percent IS NULL OR p_sum_percent <= 0 OR p_sum_percent > 100 THEN
            RAISE_APPLICATION_ERROR(-20003, 'Invalid SUM_PERCENT');
        END IF;

        IF p_pay_type NOT IN (1,2,3,4,5,6) THEN
            RAISE_APPLICATION_ERROR(-20004, 'Invalid PAY_TYPE');
        END IF;

        IF p_pay_time IS NULL THEN
            RAISE_APPLICATION_ERROR(-20005, 'PAY_TIME is required');
        END IF;

    END;
    
    
    PROCEDURE CREATE_RULE
    (
        p_cl_acc       IN VARCHAR2,
        p_co_acc       IN VARCHAR2,
        p_sum_percent  IN NUMBER,
        p_pay_type     IN NUMBER,
        p_pay_date     IN DATE DEFAULT NULL,
        p_pay_day_num  IN NUMBER DEFAULT NULL,
        p_pay_time     IN VARCHAR2
    )
    IS
    BEGIN

        validate_input
        (
            p_cl_acc,
            p_co_acc,
            p_sum_percent,
            p_pay_type,
            p_pay_time
        );

        INSERT INTO PAYMENT_RULE
        (
            CL_ACC,
            CO_ACC,
            SUM_PERCENT,
            PAY_TYPE,
            PAY_DATE,
            PAY_DAY_NUM,
            PAY_TIME,
            STATUS
        )
        VALUES
        (
            p_cl_acc,
            p_co_acc,
            p_sum_percent,
            p_pay_type,
            p_pay_date,
            p_pay_day_num,
            p_pay_time,
            1
        );

        COMMIT;

    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
    
    PROCEDURE UPDATE_RULE
    (
        p_id           IN NUMBER,
        p_cl_acc       IN VARCHAR2,
        p_co_acc       IN VARCHAR2,
        p_sum_percent  IN NUMBER,
        p_pay_type     IN NUMBER,
        p_pay_date     IN DATE DEFAULT NULL,
        p_pay_day_num  IN NUMBER DEFAULT NULL,
        p_pay_time     IN VARCHAR2,
        p_status       IN NUMBER
    )
    IS
    BEGIN

        validate_input
        (
            p_cl_acc,
            p_co_acc,
            p_sum_percent,
            p_pay_type,
            p_pay_time
        );

        UPDATE PAYMENT_RULE
        SET
            CL_ACC      = p_cl_acc,
            CO_ACC      = p_co_acc,
            SUM_PERCENT = p_sum_percent,
            PAY_TYPE    = p_pay_type,
            PAY_DATE    = p_pay_date,
            PAY_DAY_NUM = p_pay_day_num,
            PAY_TIME    = p_pay_time,
            STATUS      = p_status
        WHERE ID = p_id;

        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20010, 'RULE NOT FOUND');
        END IF;

        COMMIT;

    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
    
    
    
    PROCEDURE DELETE_RULE
    (
        p_id IN NUMBER
    )
    IS
    BEGIN

        DELETE FROM PAYMENT_RULE
        WHERE ID = p_id;

        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20011, 'RULE NOT FOUND');
        END IF;

        COMMIT;

    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END;
    
    
    
        FUNCTION GET_RULE
    (
        p_id IN NUMBER
    ) RETURN SYS_REFCURSOR
    IS
        v_res SYS_REFCURSOR;
    BEGIN

        OPEN v_res FOR
        SELECT *
        FROM PAYMENT_RULE
        WHERE ID = p_id;

        RETURN v_res;

    END;

END PKG_PAYMENT_RULE;
/
