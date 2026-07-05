INSERT INTO PAYMENT_RULE
(
    CL_ACC,
    CO_ACC,
    SUM_PERCENT,
    PAY_TYPE,
    PAY_TIME,
    STATUS,
    NEXT_RUN_DATE
)
VALUES
(
    '12345678901234567890',
    '09876543210987654321',
    10,
    2,
    '12:00:00',
    1,
    SYSDATE - 1
);

INSERT INTO PAYMENT_RULE
(
    CL_ACC,
    CO_ACC,
    SUM_PERCENT,
    PAY_TYPE,
    PAY_DAY_NUM,
    PAY_TIME,
    STATUS,
    NEXT_RUN_DATE
)
VALUES
(
    '09876543210987654321',
    '11111111111111111111',
    20,
    3,
    1, -- Monday (NEXT_DAY uses)
    '14:00:00',
    1,
    SYSDATE - 1
);

INSERT INTO PAYMENT_RULE
(
    CL_ACC,
    CO_ACC,
    SUM_PERCENT,
    PAY_TYPE,
    PAY_DAY_NUM,
    PAY_TIME,
    STATUS,
    NEXT_RUN_DATE
)
VALUES
(
    '11111111111111111111',
    '22222222222222222222',
    15,
    4,
    10,
    '09:30:00',
    1,
    SYSDATE - 1
);

INSERT INTO PAYMENT_RULE
(
    CL_ACC,
    CO_ACC,
    SUM_PERCENT,
    PAY_TYPE,
    PAY_DATE,
    PAY_TIME,
    STATUS,
    NEXT_RUN_DATE
)
VALUES
(
    '22222222222222222222',
    '12345678901234567890',
    50,
    1,
    SYSDATE,
    TO_CHAR(SYSDATE,'HH24:MI:SS'),
    1,
    SYSDATE - 1
);

