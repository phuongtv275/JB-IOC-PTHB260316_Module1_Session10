-- Tao database
create database module1_session10;

-- Tao schema
create schema exercise3;
set search_path to exercise3;

-- bảng employees lưu thông tin nhân viên: id, name, position, salary
create table employees
(
    id       serial primary key,
    name     varchar(100),
    position varchar(100),
    salary   numeric(10, 2)
);

-- Tạo bảng employees_log với cấu trúc phù hợp

create table employees_log
(
    employee_log_id serial primary key,
    employee_id     int,
    operation       varchar(6),
    old_data        jsonb,
    new_data        jsonb,
    change_time     timestamp default now()
);
-- Viết Function Trigger bằng PL/pgSQL
create or replace function fn_trg_employees_save_log()
    returns trigger as
$$
begin
    if (tg_op = 'INSERT') then
        insert into employees_log(employee_id, operation, old_data, new_data)
        values (new.id, tg_op, null, row_to_json(new));
        return new;
    elsif (tg_op = 'DELETE') then
        insert into employees_log(employee_id, operation, old_data, new_data)
        values (old.id, tg_op, row_to_json(old), null);
        return old;
    else
        insert into employees_log(employee_id, operation, old_data, new_data)
        values (new.id, tg_op, row_to_json(old), row_to_json(new));
        return new;
    end if;
end;
$$ language plpgsql;

-- Tạo Trigger gắn với bảng employees
create or replace trigger trg_employees_save_log
    after insert or update or delete
    on employees
    for each row
execute function fn_trg_employees_save_log();

-- Thực hành: chèn, cập nhật và xóa dữ liệu nhân viên, kiểm tra log có chính xác không
insert into employees(name, position, salary)
values ('Le Van T', 'developer', '20000000');

update employees
set salary = salary * 1.1
where id = 1;

delete from employees
where id = 1;

select * from employees_log;