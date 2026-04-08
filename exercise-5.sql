-- Tao database
create database module1_session10;

-- Tao schema
create schema exercise5;
set search_path to exercise5;

-- bảng customers lưu thông tin khách hàng:
create table customers
(
    id      serial primary key,
    name    varchar(100),
    email   varchar(100),
    phone   varchar(10),
    address varchar(100)
);

--     Sinh viên tự tạo bảng customers_log
create table customers_log
(
    id serial primary key ,
    customer_id int,
    operation varchar(10),
    old_data jsonb,
    new_data jsonb,
    changed_by varchar(100),
    change_time timestamp default now()
);

-- Viết Function Trigger bằng PL/pgSQL
create or replace function fn_trg_customers_save_log()
    returns trigger as
$$
begin
    if (tg_op = 'INSERT') then
        insert into customers_log(customer_id, operation, old_data, new_data, changed_by)
        values (new.id, tg_op, null, row_to_json(new), current_user);
        return new;
    elsif (tg_op = 'DELETE') then
        insert into customers_log(customer_id, operation, old_data, new_data, changed_by)
        values (old.id, tg_op, row_to_json(old), null, current_user);
        return old;
    else
        insert into customers_log(customer_id, operation, old_data, new_data, changed_by)
        values (new.id, tg_op, row_to_json(old), row_to_json(new), current_user);
        return new;
    end if;
end;
$$ language plpgsql;

-- Tạo Trigger gắn với bảng customers
create or replace trigger trg_customers_save_log
    after insert or update or delete
    on customers
    for each row
execute function fn_trg_customers_save_log();

-- Thực hành thêm/sửa/xóa dữ liệu, kiểm tra log chính xác
insert into customers(name, email, phone, address)
values ('Le Van T', 'lvt@gmail.com', 0888999000, 'Danang');

update customers
set address = 'Hanoi'
where id = 1;

delete from customers
where id = 1;

select * from customers_log