-- Create table
create table PAYMENT_QUEUE
(
  id              NUMBER(20) not null,
  rule_id         NUMBER(20) not null,
  run_date        DATE not null,
  status          NUMBER(1) default 0 not null,
  try_count       NUMBER(2) default 0 not null,
  created_at      DATE default SYSDATE not null,
  started_at      DATE,
  finished_at     DATE,
  error_text      VARCHAR2(4000),
  next_retry_date DATE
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
create index IX_QUEUE_FAST on PAYMENT_QUEUE (STATUS, RUN_DATE, RULE_ID)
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
create index IX_QUEUE_RULE on PAYMENT_QUEUE (RULE_ID)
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
create index IX_QUEUE_STATUS_RUN on PAYMENT_QUEUE (STATUS, RUN_DATE)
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
alter table PAYMENT_QUEUE
  add constraint PK_PAYMENT_QUEUE primary key (ID)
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
alter table PAYMENT_QUEUE
  add constraint FK_QUEUE_RULE foreign key (RULE_ID)
  references PAYMENT_RULE (ID);
