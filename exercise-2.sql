-- Tao database
create database module1_session10;

-- Tao schema
create schema exercise2;
set search_path to exercise2;

-- Tạo bảng customers (có id, name, credit_limit) và bảng orders (id, customer_id, order_amount)
create table customers
(
    id           serial primary key,
    name         varchar(100),
    credit_limit numeric(10, 2)
);

create table orders
(
    id           serial primary key,
    customer_id  int references customers (id),
    order_amount numeric(10, 2)
);

-- Viết Function check_credit_limit() để kiểm tra tổng giá trị đơn hàng của khách hàng trước khi insert đơn mới.
-- Nếu vượt hạn mức, raise exception
create or replace function fn_trg_check_credit_limit()
    returns trigger as
$$
declare
    v_limit_credit numeric(10, 2);
    v_total_spent  numeric(10, 2);
begin
    select credit_limit into v_limit_credit from customers c where c.id = new.customer_id;

    select sum(order_amount) into v_total_spent from orders where customer_id = new.customer_id;
    if v_total_spent is null then
        v_total_spent := 0;
    end if;

    if (v_total_spent + new.order_amount) > v_limit_credit then
        raise exception 'Hạn mức tín dụng không đủ để thực hiện giao dịch!';
    end if;
    return new;
end;
$$ language plpgsql;

-- Tạo Trigger trg_check_credit gắn với bảng orders để gọi Function trước khi insert
create or replace trigger trg_check_credit
    before insert
    on orders
    for each row
execute function fn_trg_check_credit_limit();

-- Chèn dữ liệu mẫu vào customers
insert into customers (name, credit_limit)
values ('Nguyễn Văn A', 5000000),
       ('Nguyễn Văn B', 10000000),
       ('Nguyễn Văn C', 15000000),
       ('Nguyễn Văn D', 5000000),
       ('Nguyễn Văn E', 5000000),
       ('Nguyễn Văn F', 5000000),
       ('Nguyễn Văn G', 5000000);

-- Thử insert các đơn hàng, bao gồm cả trường hợp vượt hạn mức
insert into orders (customer_id, order_amount)
values (1, 2000000);
-- Insert thành công
insert into orders (customer_id, order_amount)
values (1, 4000000);
-- Insert không thành công