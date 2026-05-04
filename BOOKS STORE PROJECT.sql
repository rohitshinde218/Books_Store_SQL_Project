-- Create Database
CREATE DATABASE OnlineBookstore

-- Switch to the database
USE OnlineBookstore

-- Create Tables
DROP TABLE IF EXISTS Books
CREATE TABLE Books 
(
    Book_ID INT IDENTITY(1,1) PRIMARY KEY,
    Title VARCHAR(100),
    Author VARCHAR(100),
    Genre VARCHAR(50),
    Published_Year INT,
    Price NUMERIC(10, 2),
    Stock INT
)
---
DROP TABLE IF EXISTS customers;
CREATE TABLE Customers 
(
    Customer_ID INT IDENTITY(1,1) PRIMARY KEY,
    Name VARCHAR(100),
    Email VARCHAR(100),
    Phone VARCHAR(15),
    City VARCHAR(50),
    Country VARCHAR(150)
)
---
DROP TABLE IF EXISTS orders;
CREATE TABLE Orders
(
    Order_ID INT IDENTITY(1,1) PRIMARY KEY,
    Customer_ID INT,
    Book_ID INT,
    Order_Date DATE,
    Quantity INT,
    Total_Amount NUMERIC(10, 2),
	FOREIGN KEY (Customer_ID) REFERENCES Customers(Customer_ID),
	FOREIGN KEY (Book_ID) REFERENCES Books(Book_ID),
)
---
SELECT * FROM Books
SELECT * FROM Customers
SELECT * FROM Orders


-- Import Data into Books Table
BULK INSERT Books
FROM 'D:\Books.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0A',
    CODEPAGE = '65001',  -- for UTF-8
    TABLOCK
);

-- Import Data into Customers Table
BULK INSERT Customers
FROM 'D:\Customers.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,  -- skip header
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    TABLOCK
);

-- Import Data into Orders Table
BULK INSERT Orders
FROM 'D:\Orders.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,  -- skip header
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0A',
    TABLOCK
);


-- 1) Retrieve all books in the "Fiction" genre:

	SELECT * FROM Books 
	WHERE Genre='Fiction';

-- 2) Find books published after the year 1950:

	SELECT * FROM Books 
	WHERE Published_year>1950;

-- 3) List all customers from the Canada:

	SELECT * FROM Customers
	WHERE Country = 'CANADA'

-- 4) Show orders placed in November 2023:

	SELECT * FROM Orders 
	WHERE order_date BETWEEN '2023-11-01' AND '2023-11-30';

-- 5) Retrieve the total stock of books available:

	SELECT SUM(stock) AS Total_Stock
	From Books;

-- 6) Find the details of the most expensive book:

	SELECT * FROM Books
	WHERE Price = (SELECT MAX(Price) FROM Books)

-- 7) Show all customers who ordered more than 1 quantity of a book:

	SELECT * FROM Orders 
	WHERE quantity > 1;

-- 8) Retrieve all orders where the total amount exceeds $20:

	SELECT * FROM Orders 
	WHERE total_amount > 20;

-- 9) List all genres available in the Books table:

	SELECT DISTINCT genre FROM Books;


-- 10) Find the book with the lowest stock:

	SELECT * FROM Books
	WHERE Stock = (SELECT MIN(Stock) FROM Books);


-- 11) Calculate the total revenue generated from all orders:
	
	SELECT SUM(total_amount) As Revenue 
	FROM Orders;


-- 12) Retrieve the total number of books sold for each genre:

	SELECT b.Genre, SUM(o.Quantity) AS Total_Books_sold
	FROM Orders o
	JOIN Books b ON o.book_id = b.book_id
	GROUP BY b.Genre;


-- 13) Find the average price of books in the "Fantasy" genre:

	SELECT AVG(price) AS Average_Price
	FROM Books
	WHERE Genre = 'Fantasy';


-- 14) List customers who have placed at least 2 orders:

	SELECT o.customer_id, 
		c.name, 
		COUNT(o.Order_id) AS ORDER_COUNT
	FROM orders o
	JOIN customers c ON o.customer_id=c.customer_id
	GROUP BY o.customer_id, c.name
	HAVING COUNT(Order_id) >=2;

-- 15) Find the most frequently ordered book:

	SELECT TOP 1 
		o.book_id, 
		b.title, 
		COUNT(o.order_id) AS order_count
	FROM orders o
	JOIN books b ON o.book_id = b.book_id
	GROUP BY o.book_id, b.title
	ORDER BY order_count DESC;


-- 16) Show the top 3 most expensive books of 'Fantasy' Genre :
	
	SELECT TOP 3 * FROM books
	WHERE genre = 'Fantasy'
	ORDER BY price DESC;



-- 17) Retrieve the total quantity of books sold by each author:

	SELECT b.author, 
		SUM(o.quantity) AS Total_Books_Sold
	FROM orders o
	JOIN books b ON o.book_id=b.book_id
	GROUP BY b.Author;

-- 18) List the cities where customers who spent over $30 are located:
	
	SELECT DISTINCT c.city, 
		total_amount
	FROM orders o
	JOIN customers c ON o.customer_id=c.customer_id
	WHERE o.total_amount > 30;

-- 19) Find the customer who spent the most on orders:

	SELECT TOP 1
		c.customer_id, 
		c.name, 
		SUM(o.total_amount) AS Total_Spent
	FROM orders o
	JOIN customers c ON o.customer_id = c.customer_id
	GROUP BY c.customer_id, c.name
	ORDER BY Total_Spent DESC;


--20) Calculate the stock remaining after fulfilling all orders:

	SELECT b.book_id,
		b.title, 
		b.stock, 
		COALESCE(SUM(o.quantity),0) AS Order_quantity,  
		b.stock- COALESCE(SUM(o.quantity),0) AS Remaining_Quantity
	FROM books b
	LEFT JOIN orders o ON b.book_id=o.book_id
	GROUP BY b.book_id, b.title, b.stock ORDER BY b.book_id;






