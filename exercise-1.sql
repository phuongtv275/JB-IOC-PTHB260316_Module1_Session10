-- Tao database
create database module1_session10;

-- Tao schema
create schema exercise1;
set search_path to exercise1;

-- Tạo bảng products với các cột: id, name, price, last_modified
create table products(
    id serial primary key ,
    name varchar(100) not null ,
    price numeric(10,2) ,
    last_modified timestamp default now()
);

-- Viết Function update_last_modified() bằng PL/pgSQL để tự động cập nhật last_modified mỗi khi bản ghi được cập nhật
create or replace function fn_trg_update_last_modified()
returns trigger as
    $$
    begin
        new.last_modified = now();
        return new;
    end;
    $$ language plpgsql;

-- Tạo Trigger trg_update_last_modified gắn với bảng products để gọi Function trước khi thực hiện UPDATE
create or replace trigger trg_update_last_modified
    before update
    on products
    for each row
execute function fn_trg_update_last_modified();

-- Chèn dữ liệu mẫu vào bảng products
insert into products(name, price)
values ('Product 1', 12.22),
       ('Product 2', 13.22),
       ('Product 3', 14.22),
       ('Product 4', 15.22),
       ('Product 5', 16.22);

-- Thử UPDATE giá sản phẩm và kiểm tra xem trường last_modified đã được cập nhật chưa
update products
set price = price * 1.1
where id = 2;

-- Kết quả: last modified của row được update đã thay đổi về đúng thời gian mà câu lệnh insert được gọi