-- Tao database
create database module1_session10;

-- Tao schema
create schema exercise4;
set search_path to exercise4;

-- bảng products lưu thông tin sản phẩm: id, name, stock và bảng orders: id, product_id, quantity
create table products
(
    id    serial primary key,
    name  varchar(100) not null,
    stock int check ( stock >= 0 )
);

create table orders
(
    id         serial primary key,
    product_id int references products (id),
    quantity   int check ( quantity >= 0 )
);

create or replace function fn_trg_update_stock()
    returns trigger as
$$
begin
    update products
    set stock = case
                    when (tg_op = 'INSERT') then stock - new.quantity
                    when (tg_op = 'DELETE') then stock + old.quantity
                    else stock + old.quantity - new.quantity
        end
    where id = case
                   when (tg_op = 'DELETE') then old.product_id
                   else new.product_id
        end;
    return new;

exception
    when check_violation then
        raise exception 'Số lượng hàng tồn kho không hợp lệ';
    when others then
        raise exception 'Lỗi hệ thống %', SQLERRM;
end;
$$ language plpgsql;

-- Tạo Trigger gắn với bảng orders
create or replace trigger trg_update_stock
    after insert or update or delete
    on orders
    for each row
execute function fn_trg_update_stock();

-- Thực hành insert/update/delete đơn hàng và kiểm tra tồn kho products
insert into products(name, stock)
values ('Product 1', 20);

select * from products;

insert into orders(product_id, quantity)
values (1, 15);

select * from products;

update orders
set quantity = quantity - 3
where id = 1;

select * from products;

delete
from orders
where id = 1;

select * from products;

insert into orders(product_id, quantity)
values (1, 30);