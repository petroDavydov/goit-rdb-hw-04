-- -1-

create schema if not exists LibraryManagement;

use LibraryManagement;

create table if not exists authors(
	author_id int auto_increment primary key,
	author_name varchar(50) not null
);

create table if not exists genres(
	genre_id int auto_increment primary key,
    genre_name varchar(20) not null
);

create table if not exists books(
	book_id int auto_increment primary key,
    title varchar(100) not null,
    publication_year year not null,
    author_id int not null,
    genre_id int not null,
    foreign key (author_id) references authors(author_id),
    foreign key (genre_id) references genres(genre_id)
);

create table if not exists users(
	user_id int auto_increment primary key,
    username varchar(20) not null,
    email varchar(100) not null,
    constraint check_email check (email like '%_@_%._%') -- спробував додати перевірку на email
);

create table if not exists borrowed_books(
	borrow_id int auto_increment primary key,
    borrow_date date not null,
    return_date date,
    status Enum('in use', 'returned') default 'in use', -- додано якщо книга ще використовується
	book_id int not null,
    user_id int not null,
    foreign key (book_id) references books(book_id),
    foreign key (user_id) references users(user_id)
);

-- -2-
insert into authors(author_name)
values ('Richard Bach'), ('Paulo Coelho');

insert into genres(genre_name)
values ('novel'), ('allegory');

insert into books(title, publication_year, author_id, genre_id)
values ('Illusions', 1977, 1, 1), ('The Alchemist', 1988, 2, 2);

insert into users(username, email)
values ('Petro', 'petro@gmail.com'), ('Inna', 'inna@gmail.com');

insert into borrowed_books(borrow_date, return_date, book_id, user_id, status)
values ('2025-12-25', default, 1, 1, default ), ('2025-10-10', '2025-11-11', 2, 2, 'returned')


-- -3-
use mydb_import; 
-- order_details, orders, customers, products,
-- categories, employees, shippers, suppliers
-- орієнтуємося на клієнта!!!

-- цей варіант виконує завдання 3 та з'єднює всі таблиці по ключу, спробуємо надати аліаси та вибрати колонки, уявимо що ми орієнтуємося на клієнта і нам поотрібно до певного дед лайну закрити всі питаннчя по всіх клієнтах які в нас обслуговуються.
SELECT *
FROM customers
    INNER JOIN orders ON customers.id = orders.customer_id
    INNER JOIN order_details ON orders.id = order_details.order_id
    INNER JOIN products ON products.id = order_details.product_id
    INNER JOIN categories ON categories.id = products.category_id
    INNER JOIN suppliers ON suppliers.id = products.supplier_id
    INNER JOIN employees ON employees.employee_id = orders.employee_id
    INNER JOIN shippers ON shippers.id = orders.shipper_id
;

-- варіант з ОРІЄНТАЦЄЮ НА КЛІЄНТА більш зручний але з більшими строчками коду.
-- -3.2-

select
	customers.id as customers_id, -- id клієнта
    customers.name as customers_name, -- ім'я клієнта
    orders.id as order_id, --id замовлення
    orders.date as order_date, -- дата замовлення
    concat(employees.first_name, ' ', employees.last_name) as employee_name, -- співробітник, який збирав/оформлював/працював з замовленням
    shippers.name as shipper_name, -- перевізник
    products.name as product_name, -- заказаний продукт
    categories.name as category_name, -- категорія продукта для полегшення пошуку
    suppliers.name as supplier_name, -- постачальник для уточненняб для поліпшення пошуку робітнику який збирає посилку
    order_details.quantity -- кількість заказаного продукту
FROM customers
    INNER JOIN orders ON customers.id = orders.customer_id
    INNER JOIN order_details ON orders.id = order_details.order_id
    INNER JOIN products ON products.id = order_details.product_id
    INNER JOIN categories ON categories.id = products.category_id
    INNER JOIN suppliers ON suppliers.id = products.supplier_id
    INNER JOIN employees ON employees.employee_id = orders.employee_id
    INNER JOIN shippers ON shippers.id = orders.shipper_id
;


-- -4-
-- -4.1-

SELECT count(*)	
FROM customers
    inner join orders on customers.id = orders.customer_id
    inner join order_details on orders.id = order_details.order_id
    inner join products on products.id = order_details.product_id
    inner join categories on categories.id = products.category_id
    inner join suppliers on suppliers.id = products.supplier_id
    inner join employees on employees.employee_id = orders.employee_id
    inner join shippers on shippers.id = orders.shipper_id
;


-- -4.2-

-- SELECT count(*)	
-- FROM customers
--     left join orders on customers.id = orders.customer_id
--     left join order_details on orders.id = order_details.order_id
--     left join products on products.id = order_details.product_id
--     right join categories on categories.id = products.category_id
--     right join suppliers on suppliers.id = products.supplier_id
--     right join employees on employees.employee_id = orders.employee_id
--     right join shippers on shippers.id = orders.shipper_id
-- ;

-- -4.3-

SELECT *	
FROM customers
    inner join orders on customers.id = orders.customer_id
    inner join order_details on orders.id = order_details.order_id
    inner join products on products.id = order_details.product_id
    inner join categories on categories.id = products.category_id
    inner join suppliers on suppliers.id = products.supplier_id
    inner join employees on employees.employee_id = orders.employee_id
    inner join shippers on shippers.id = orders.shipper_id
where employees.employee_id > 3 and employees.employee_id <= 10
;

-- -4.4-
select
	categories.name as category,
    count(categories.name) as count,
    avg(order_details.quantity) as avg_quantity
FROM customers
    inner join orders on customers.id = orders.customer_id
    inner join order_details on orders.id = order_details.order_id
    inner join products on products.id = order_details.product_id
    inner join categories on categories.id = products.category_id
    inner join suppliers on suppliers.id = products.supplier_id
    inner join employees on employees.employee_id = orders.employee_id
    inner join shippers on shippers.id = orders.shipper_id
where employees.employee_id > 3 and employees.employee_id <=10
group by categories.name
;
-- -4.5-

select
	categories.name as category,
    count(categories.name) as count,
    avg(order_details.quantity) as avg_quantity
FROM customers
    inner join orders on customers.id = orders.customer_id
    inner join order_details on orders.id = order_details.order_id
    inner join products on products.id = order_details.product_id
    inner join categories on categories.id = products.category_id
    inner join suppliers on suppliers.id = products.supplier_id
    inner join employees on employees.employee_id = orders.employee_id
    inner join shippers on shippers.id = orders.shipper_id
where employees.employee_id > 3 and employees.employee_id <=10
group by categories.name
having avg_quantity > 21
;

-- -4.6- 

select
	categories.name as category,
    count(categories.name) as count,
    avg(order_details.quantity) as avg_quantity
FROM customers
    inner join orders on customers.id = orders.customer_id
    inner join order_details on orders.id = order_details.order_id
    inner join products on products.id = order_details.product_id
    inner join categories on categories.id = products.category_id
    inner join suppliers on suppliers.id = products.supplier_id
    inner join employees on employees.employee_id = orders.employee_id
    inner join shippers on shippers.id = orders.shipper_id
where employees.employee_id > 3 and employees.employee_id <=10
group by categories.name
having avg_quantity > 21
order by count desc
;

-- -4.7-

select
	categories.name as category,
    count(categories.name) as count,
    avg(order_details.quantity) as avg_quantity
FROM customers
    inner join orders on customers.id = orders.customer_id
    inner join order_details on orders.id = order_details.order_id
    inner join products on products.id = order_details.product_id
    inner join categories on categories.id = products.category_id
    inner join suppliers on suppliers.id = products.supplier_id
    inner join employees on employees.employee_id = orders.employee_id
    inner join shippers on shippers.id = orders.shipper_id
where employees.employee_id > 3 and employees.employee_id <=10
group by categories.name
having avg_quantity > 21
order by count desc
limit 4 offset 1
;