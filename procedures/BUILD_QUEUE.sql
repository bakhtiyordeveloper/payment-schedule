CREATE OR REPLACE NONEDITIONABLE PROCEDURE BUILD_QUEUE
IS

    v_next DATE;

    -- DAY NUMBER -> DAY NAME (NEXT_DAY safe)
    FUNCTION get_day_name(p_day NUMBER)
    RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE p_day
            WHEN 1 THEN 'MONDAY'
            WHEN 2 THEN 'TUESDAY'
            WHEN 3 THEN 'WEDNESDAY'
            WHEN 4 THEN 'THURSDAY'
            WHEN 5 THEN 'FRIDAY'
            WHEN 6 THEN 'SATURDAY'
            WHEN 7 THEN 'SUNDAY'
        END;
    END;

    -- NEXT RUN CALCULATOR
    FUNCTION calc_next_run_date
    (
        p_type      NUMBER,
        p_day_num   NUMBER,
        p_time      VARCHAR2,
        p_last_run  DATE
    )
    RETURN DATE
    IS
        v_time DATE;
        v_next_local DATE;
    BEGIN

        v_time := TO_DATE(p_time, 'HH24:MI:SS');

        -- 1 = ONE TIME (finished after run)
        IF p_type = 1 THEN
            RETURN NULL;
        END IF;

        -- 2 = DAILY
        IF p_type = 2 THEN

            v_next_local :=
                TRUNC(SYSDATE)
                + (v_time - TRUNC(v_time));

            IF v_next_local <= SYSDATE THEN
                v_next_local := v_next_local + 1;
            END IF;

            RETURN v_next_local;
        END IF;

        -- 3 = WEEKLY
        IF p_type = 3 THEN
            RETURN NEXT_DAY(SYSDATE, get_day_name(p_day_num));
        END IF;

        -- 4 = MONTHLY
        IF p_type = 4 THEN
            RETURN ADD_MONTHS(TRUNC(SYSDATE,'MM'),1)
                   + (p_day_num - 1);
        END IF;

        -- 5 = QUARTERLY
        IF p_type = 5 THEN
            RETURN ADD_MONTHS(SYSDATE,3);
        END IF;

        -- 6 = YEARLY
        IF p_type = 6 THEN
            RETURN ADD_MONTHS(SYSDATE,12);
        END IF;

        RETURN NULL;

    END;

BEGIN

    FOR r IN (
        SELECT *
        FROM PAYMENT_RULE
        WHERE STATUS = 1
          AND NEXT_RUN_DATE <= SYSDATE
        FOR UPDATE SKIP LOCKED
    )
    LOOP

        -- 1. INSERT INTO QUEUE
        INSERT INTO PAYMENT_QUEUE
        (
            ID,
            RULE_ID,
            RUN_DATE,
            STATUS,
            CREATED_AT
        )
        VALUES
        (
            SEQ_PAYMENT_QUEUE.NEXTVAL,
            r.ID,
            SYSDATE,
            0,
            SYSDATE
        );

        -- 2. CALCULATE NEXT RUN DATE
        v_next := calc_next_run_date(
                    r.PAY_TYPE,
                    r.PAY_DAY_NUM,
                    r.PAY_TIME,
                    r.LAST_RUN_DATE
                  );

        -- 3. UPDATE RULE
        UPDATE PAYMENT_RULE
        SET
            LAST_RUN_DATE = SYSDATE,
            NEXT_RUN_DATE = v_next
        WHERE ID = r.ID;

    END LOOP;

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
