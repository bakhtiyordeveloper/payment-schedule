-- Create table
create table PAYMENT_HISTORY
(
  id              NUMBER(20) not null,
  rule_id         NUMBER(20) not null,
  cl_acc          VARCHAR2(20) not null,
  co_acc          VARCHAR2(20) not null,
  amount          NUMBER(18,2) not null,
  pay_date        DATE default SYSDATE not null,
  status          NUMBER(1) not null,
  error_text      VARCHAR2(4000),
  bal_before      NUMBER(18,2),
  bal_after       NUMBER(18,2),
  idempotency_key VARCHAR2(64)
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
create unique index UX_PAYMENT_IDEMP on PAYMENT_HISTORY (IDEMPOTENCY_KEY)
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
alter table PAYMENT_HISTORY
  add constraint PK_PAYMENT_HISTORY primary key (ID)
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
