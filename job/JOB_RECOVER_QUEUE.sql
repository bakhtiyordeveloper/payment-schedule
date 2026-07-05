BEGIN
    DBMS_SCHEDULER.CREATE_JOB (
        job_name        => 'JOB_RECOVER_QUEUE',
        job_type        => 'STORED_PROCEDURE',
        job_action      => 'RECOVER_STUCK_QUEUES',
        start_date      => SYSTIMESTAMP,
        repeat_interval => 'FREQ=MINUTELY;INTERVAL=5',
        enabled         => TRUE
    );
END;
/