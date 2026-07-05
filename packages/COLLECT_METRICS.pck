create or replace package COLLECT_METRICS is

  -- Author  : USER
  -- Created : 04.07.2026 17:02:27
  -- Purpose : 
  
  PROCEDURE COLLECT_METRICS;

end COLLECT_METRICS;
/
create or replace package body COLLECT_METRICS is

  PROCEDURE COLLECT_METRICS
  IS
   v_id number;
  BEGIN
    
     v_id := SEQ_PAYMENT_HISTORY.NEXTVAL;

      INSERT INTO PAYMENT_METRICS
      (
          ID,
          METRIC_DATE,
          TOTAL_TASKS,
          SUCCESS_COUNT,
          FAILED_COUNT,
          DEAD_COUNT
      )
      SELECT
          v_id,
          TRUNC(SYSDATE),
          COUNT(*),
          SUM(CASE WHEN STATUS=2 THEN 1 ELSE 0 END),
          SUM(CASE WHEN STATUS=3 THEN 1 ELSE 0 END),
          SUM(CASE WHEN STATUS=4 THEN 1 ELSE 0 END)
      FROM PAYMENT_QUEUE;

      COMMIT;

  END;
end COLLECT_METRICS;
/
