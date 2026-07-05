BEGIN
    DBMS_SCHEDULER.CREATE_JOB (
        job_name        => 'JOB_BUILD_PAYMENT_QUEUE',
        job_type        => 'STORED_PROCEDURE',
        job_action      => 'BUILD_QUEUE',
        start_date      => SYSTIMESTAMP,
        repeat_interval => 'FREQ=MINUTELY;INTERVAL=1',
        enabled         => TRUE
    );
END;
/