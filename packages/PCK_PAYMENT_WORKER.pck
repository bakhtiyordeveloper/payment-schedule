CREATE OR REPLACE PACKAGE PCK_PAYMENT_WORKER AS

    PROCEDURE PROCESS_QUEUE(p_limit NUMBER DEFAULT 100);

    PROCEDURE EXECUTE_PAYMENT(p_queue_id NUMBER);

END;
/
CREATE OR REPLACE PACKAGE BODY PCK_PAYMENT_WORKER AS

  PROCEDURE PROCESS_QUEUE(p_limit NUMBER DEFAULT 100)
  IS
  BEGIN

      FOR r IN
      (
          SELECT *
          FROM PAYMENT_QUEUE
          WHERE STATUS = 0
          ORDER BY RUN_DATE
          FETCH FIRST p_limit ROWS ONLY
          FOR UPDATE SKIP LOCKED
      )
      LOOP

          UPDATE PAYMENT_QUEUE
          SET STATUS = 1,
              STARTED_AT = SYSDATE
          WHERE ID = r.ID;

          COMMIT;

          EXECUTE_PAYMENT(r.ID);

      END LOOP;

  END;
  
  
  PROCEDURE EXECUTE_PAYMENT(p_queue_id NUMBER)
  IS

      v_rule        PAYMENT_RULE%ROWTYPE;

      v_amount      NUMBER(18,2);

      v_bal_before  NUMBER(18,2);
      v_bal_after   NUMBER(18,2);
      
      v_err VARCHAR2(4000);

  BEGIN

      SELECT r.*
      INTO v_rule
      FROM PAYMENT_QUEUE q
      JOIN PAYMENT_RULE r ON r.ID = q.RULE_ID
      WHERE q.ID = p_queue_id;

      -- AMOUNT CALC
      SELECT BALANCE
      INTO v_bal_before
      FROM ACCOUNT
      WHERE ACC_NO = v_rule.CL_ACC
      FOR UPDATE;

      v_amount := v_bal_before * v_rule.SUM_PERCENT / 100;

      -- balance check
      IF v_bal_before < v_amount THEN
          RAISE_APPLICATION_ERROR(-20050, 'INSUFFICIENT FUNDS');
      END IF;

      -- debit
      UPDATE ACCOUNT
      SET BALANCE = BALANCE - v_amount
      WHERE ACC_NO = v_rule.CL_ACC;

      -- credit
      UPDATE ACCOUNT
      SET BALANCE = BALANCE + v_amount
      WHERE ACC_NO = v_rule.CO_ACC;

      -- after balance
      SELECT BALANCE INTO v_bal_after
      FROM ACCOUNT
      WHERE ACC_NO = v_rule.CL_ACC;

      -- history
      INSERT INTO PAYMENT_HISTORY
      (
          ID,
          RULE_ID,
          CL_ACC,
          CO_ACC,
          AMOUNT,
          STATUS,
          BAL_BEFORE,
          BAL_AFTER
      )
      VALUES
      (
          SEQ_PAYMENT_HISTORY.NEXTVAL,
          v_rule.ID,
          v_rule.CL_ACC,
          v_rule.CO_ACC,
          v_amount,
          1,
          v_bal_before,
          v_bal_after
      );

      UPDATE PAYMENT_QUEUE
      SET STATUS = 2,
          FINISHED_AT = SYSDATE
      WHERE ID = p_queue_id;

      COMMIT;

  EXCEPTION
      WHEN OTHERS THEN

          ROLLBACK;

          v_err := SQLERRM;

          UPDATE PAYMENT_QUEUE
          SET STATUS = 3,
              ERROR_TEXT = v_err,
              TRY_COUNT = NVL(TRY_COUNT,0)+1
          WHERE ID = p_queue_id;

          COMMIT;

  END;

END;
/
