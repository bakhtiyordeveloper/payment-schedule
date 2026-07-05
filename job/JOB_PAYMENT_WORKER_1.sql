BEGIN
    DBMS_SCHEDULER.CREATE_JOB (
        job_name        => 'JOB_PAYMENT_WORKER_1',
        job_type        => 'STORED_PROCEDURE',
        job_action      => 'PCK_PAYMENT_WORKER.PROCESS_QUEUE',
        start_date      => SYSTIMESTAMP,
        repeat_interval => 'FREQ=SECONDLY;INTERVAL=5',
        enabled         => TRUE
    );
END;
/