BEGIN
    DBMS_SCHEDULER.CREATE_JOB (
        job_name        => 'JOB_PAYMENT_METRICS',
        job_type        => 'STORED_PROCEDURE',
        job_action      => 'COLLECT_METRICS.COLLECT_METRICS',
        start_date      => SYSTIMESTAMP,
        repeat_interval => 'FREQ=MINUTELY;INTERVAL=10',
        enabled         => TRUE
    );
END;
/