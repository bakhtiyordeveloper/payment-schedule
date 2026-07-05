-- Create table
create table PAYMENT_RULE
(
  id            NUMBER(20) not null,
  cl_acc        VARCHAR2(20) not null,
  co_acc        VARCHAR2(20) not null,
  sum_percent   NUMBER(5,2) not null,
  pay_type      NUMBER(1) not null,
  pay_date      DATE,
  pay_day_num   NUMBER(3),
  pay_time      VARCHAR2(8),
  status        NUMBER(1) default 1 not null,
  created_at    DATE default SYSDATE not null,
  updated_at    DATE,
  next_run_date DATE,
  last_run_date DATE
)
tablespace SYSTEM
  pctfree 10
  pctused 40
  initrans 1
  maxtrans 255
  storage
  (
    initial 64K
    next 1M
    minextents 1
    maxextents unlimited
  );
-- Create/Recreate indexes 
create index IX_PAYMENT_RULE_CL_ACC on PAYMENT_RULE (CL_ACC)
  tablespace SYSTEM
  pctfree 10
  initrans 2
  maxtrans 255
  storage
  (
    initial 64K
    next 1M
    minextents 1
    maxextents unlimited
  );
create index IX_PAYMENT_RULE_CO_ACC on PAYMENT_RULE (CO_ACC)
  tablespace SYSTEM
  pctfree 10
  initrans 2
  maxtrans 255
  storage
  (
    initial 64K
    next 1M
    minextents 1
    maxextents unlimited
  );
create index IX_PAYMENT_RULE_STATUS on PAYMENT_RULE (STATUS)
  tablespace SYSTEM
  pctfree 10
  initrans 2
  maxtrans 255
  storage
  (
    initial 64K
    next 1M
    minextents 1
    maxextents unlimited
  );
-- Create/Recreate primary, unique and foreign key constraints 
alter table PAYMENT_RULE
  add constraint PK_PAYMENT_RULE primary key (ID)
  using index
  tablespace SYSTEM
  pctfree 10
  initrans 2
  maxtrans 255
  storage
  (
    initial 64K
    next 1M
    minextents 1
    maxextents unlimited
  );
-- Create/Recreate check constraints 
alter table PAYMENT_RULE
  add constraint CHK_PAYMENT_RULE_ACC1
  check (LENGTH(CL_ACC)=20);
alter table PAYMENT_RULE
  add constraint CHK_PAYMENT_RULE_ACC2
  check (LENGTH(CO_ACC)=20);
alter table PAYMENT_RULE
  add constraint CHK_PAYMENT_RULE_PERCENT
  check (SUM_PERCENT > 0
    AND
    SUM_PERCENT <=100);
alter table PAYMENT_RULE
  add constraint CHK_PAYMENT_RULE_STATUS
  check (STATUS IN
    (
        0,
        1
    ));
alter table PAYMENT_RULE
  add constraint CHK_PAYMENT_RULE_TYPE
  check (PAY_TYPE IN
    (
        1,2,3,4,5,6
    ));
