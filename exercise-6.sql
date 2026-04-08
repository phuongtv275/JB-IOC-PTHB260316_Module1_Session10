-- Tao database
create database module1_session10;

-- Tao schema
create schema exercise6;
set search_path to exercise6;

-- Bảng products lưu thông tin sản phẩm:
create table products
(
    id    serial primary key,
    name  varchar(100),
    stock int check (stock >= 0) /*Ràng buộc cứng: Tồn kho không bao giờ được âm*/
);

-- Bảng orders lưu đơn hàng
create table orders
(
    id           serial primary key,
    product_id   int references products (id),
    quantity     int check (quantity > 0),
    order_status varchar(50) default 'PENDING'
);

-- Sinh viên tự viết Function Trigger bằng PL/pgSQL
create or replace function fn_trg_manage_inventory()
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
    /*Chỉ cho phép insert/update nếu tồn kho đủ, ngăn chặn đơn hàng vượt quá số lượng hiện có*/
    /*-> Sử dụng exception để bắt lỗi stock >= 0*/
    when check_violation then
        raise exception 'Số lượng hàng tồn kho không hợp lệ';
    when others then
        raise exception 'Lỗi hệ thống %', SQLERRM;
end;
$$ language plpgsql;

-- Tạo Trigger gắn với bảng orders
create or replace trigger trg_orders_inventory
    before insert or update or delete
    on orders
    for each row
execute function fn_trg_manage_inventory();

-- Thực hành insert/update/delete đơn hàng, kiểm tra tồn kho products
insert into products (name, stock)
values ('iPhone 15 Pro', 10);

select * from products;

insert into orders(product_id, quantity)
values (1, 5);

select * from products;

update orders
set quantity = 7
where id = 1;

select * from products;

update orders
set quantity = 12
where id = 1;

-- -> exeption ERROR: Số lượng hàng tồn kho không hợp lệ

delete from orders
where id = 1;

select * from products;

insert into orders(product_id, quantity)
values (1, 15);
-- -> exeption ERROR: Số lượng hàng tồn kho không hợp lệ