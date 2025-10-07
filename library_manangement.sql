
CREATE DATABASE library

-- 1. Authors Table
CREATE TABLE Authors (
    author_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100)
);

-- 2. Books Table
CREATE TABLE Books (
    book_id INT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author_id INT,
    category VARCHAR(50),
    isbn VARCHAR(20) UNIQUE,
    published_date DATE,
    price DECIMAL(10, 2),
    available_copies INT,
    FOREIGN KEY (author_id) REFERENCES Authors(author_id)
);

-- 3. Members Table
CREATE TABLE Members (
    member_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    phone_number VARCHAR(15),
    membership_date DATE
);

-- 4. Transactions Table (For borrowing and returning books)
CREATE TABLE Transactions (
    transaction_id INT PRIMARY KEY,
    member_id INT,
    book_id INT,
    borrow_date DATE NOT NULL,
    return_date DATE, -- NULL if the book is still borrowed
    fine_amount DECIMAL(5, 2) DEFAULT 0.00,
    FOREIGN KEY (member_id) REFERENCES Members(member_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id)
);
1. Implement CRUD Operations
1.1 Insert new books, authors, and members

INSERT INTO Authors (author_id, name, email)
VALUES (101, 'J.K. Rowling', 'jk.rowling@example.com');
INSERT INTO Members (member_id, name, email, phone_number, membership_date)
VALUES (201, 'Alice Johnson', 'alice.j@email.com', '555-1234', CURDATE());
INSERT INTO Books (book_id, title, author_id, category, isbn, published_date, price, available_copies)
VALUES (1, 'Fantastic Beasts', 101, 'Fantasy', '978-0590353403', '2016-01-01', 350.50, 8);VALUES ('Harry Potter and the Sorcerer''s Stone', 1, 'Fantasy', '978-0747532743', '1997-06-26', 15.99, 5);



1.2 Update book availability after a book is borrowed or returned
UPDATE Books
SET available_copies = available_copies - 1
WHERE book_id = 101;


UPDATE Books
SET available_copies = available_copies + 1
WHERE book_id = 101;
1.3 Delete members who haven't borrowed any books in the last yea
DELETE FROM Members
WHERE member_id NOT IN (

    SELECT DISTINCT member_id
    FROM Transactions
    WHERE borrow_date >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)
);

1.4 Retrieve all books with available copies
SELECT
    book_id,
    title,
    available_copies
FROM
    Books
WHERE
    available_copies > 0;
2. Use SQL Clauses (WHERE, HAVING, LIMIT)
2.1 Get books published after the year 2015
SELECT
    title,
    published_date
FROM
    Books
WHERE
    published_date > '2015-12-31';
2.2 Retrieve the top 5 most expensive books
SELECT
    title,
    price
FROM
    Books
ORDER BY
    price DESC
LIMIT 5;
2.3 Find members who joined before 2022
SELECT
    name,
    membership_date
FROM
    Members
WHERE
    membership_date < '2022-01-01';


3. Apply SQL Operators (AND, OR, NOT)
3.1 Get books where category = 'Science' AND price < 500.
SELECT
    title,
    category,
    price
FROM
    Books
WHERE
    category = 'Science' AND price < 500.00;
3.2 Find all books that are NOT available for borrowing.
SELECT
    title,
    available_copies
FROM
    Books
WHERE
    available_copies = 0;
3.3 List all members who joined after 2020 OR have borrowed more than 3 books.
SELECT
    M.name,
    M.membership_date
FROM
    Members M
LEFT JOIN (
   
    SELECT
        member_id,
        COUNT(transaction_id) AS BooksBorrowed
    FROM
        Transactions
    GROUP BY
        member_id
) AS T ON M.member_id = T.member_id
WHERE
   
    M.membership_date > '2020-12-31'
    OR
   
    COALESCE(T.BooksBorrowed, 0) > 3;
4. Sorting & Grouping Data (ORDER BY, GROUP BY)
4.1 List all books sorted by title in alphabetical order.
SELECT
    title,
    author_id,
    price
FROM
    Books
ORDER BY
    title ASC;
4.2 Display the number of books borrowed by each member.
SELECT
    M.name AS MemberName,
    COUNT(T.book_id) AS TotalBooksBorrowed
FROM
    Members M
JOIN
    Transactions T ON M.member_id = T.member_id
GROUP BY
    M.member_id, M.name
ORDER BY
    TotalBooksBorrowed DESC;
4.3 Group books by category and show the total count.
SELECT
    category,
    COUNT(book_id) AS BookCount
FROM
    Books
GROUP BY
    category
ORDER BY
    BookCount DESC;
5. Use Aggregate Functions (SUM, AVG, MAX, MIN, COUNT)
5.1 Find the total number of books in each category
SELECT
    category,
    COUNT(book_id) AS TotalBooks
FROM
    Books
GROUP BY
    category
ORDER BY
    TotalBooks DESC;

5.2 Calculate the average price of books in the library.
SELECT
    AVG(price) AS AverageBookPrice
FROM
    Books;
5.3 Identify the most borrowed book.
SELECT
    B.title,
    COUNT(T.book_id) AS BorrowCount
FROM
    Books B
JOIN
    Transactions T ON B.book_id = T.book_id
GROUP BY
    B.book_id, B.title
ORDER BY
    BorrowCount DESC
LIMIT 1;
5.4 Calculate the total fines collected.
SELECT
    SUM(fine_amount) AS TotalFinesCollected
FROM
    Transactions;
6. Establish Primary & Foreign Key Relationships
6.1 Ensure books are linked to authors.
-- In the Books table DDL:
-- author_id INT,
-- FOREIGN KEY (author_id) REFERENCES Authors(author_id)
6.2 Establish relationships between members and their transactions.
-- In the Transactions table DDL:
-- member_id INT,
-- FOREIGN KEY (member_id) REFERENCES Members(member_id)
7. Implement Joins
7.1 Retrieve a list of books along with their respective author names using INNER JOIN.
SQL
SELECT
    B.title,
    A.name AS AuthorName
FROM
    Books B
INNER JOIN
    Authors A ON B.author_id = A.author_id;

7.2 Get details of members who have borrowed books using LEFT JOIN.SELECT
SELECT
    M.name AS MemberName,
    T.borrow_date,
    B.title AS BookTitle
FROM
    Members M
LEFT JOIN
    Transactions T ON M.member_id = T.member_id
LEFT JOIN
    Books B ON T.book_id = B.book_id
WHERE
    T.transaction_id IS NOT NULL;________________________________________
7.3 Find books that haven't been borrowed using RIGHT JOIN.
SQL
SELECT
    B.title
FROM
    Transactions T
RIGHT JOIN
    Books B ON T.book_id = B.book_id
WHERE
    T.transaction_id IS NULL;
________________________________________
7.4 Show members who have never borrowed a book using FULL OUTER JOIN.
SELECT
    M.name
FROM
    Members M
LEFT JOIN
    Transactions T ON M.member_id = T.member_id
WHERE
    T.transaction_id IS NULL;
________________________________________
8. Use Subqueries
8.1 Find books that were borrowed by members who registered after 2022.



SELECT DISTINCT
    B.title,
    M.name AS BorrowerName
FROM
    Books B
JOIN
    Transactions T ON B.book_id = T.book_id
JOIN
    Members M ON T.member_id = M.member_id
WHERE
    M.member_id IN (
        SELECT member_id
        FROM Members
        WHERE membership_date > '2022-12-31'
    );
________________________________________
8.2 Identify the most borrowed book using a subquery.
SELECT
    B.title,
    COUNT(T.book_id) AS BorrowCount
FROM
    Books B
JOIN
    Transactions T ON B.book_id = T.book_id
GROUP BY
    B.book_id, B.title
HAVING
    COUNT(T.book_id) = (
        SELECT
            COUNT(book_id)
        FROM
            Transactions
        GROUP BY
            book_id
        ORDER BY 1 DESC
        LIMIT 1
    );
________________________________________
8.3 Get members who have never borrowed a book.
SQL
SELECT
    name
FROM
    Members
WHERE
    member_id NOT IN (
        SELECT DISTINCT member_id
        FROM Transactions
    );
9. Implement Date & Time Functions
9.1 Extract the year from published_date to count books by publication year.
SELECT
    YEAR(published_date) AS PublicationYear,
    COUNT(book_id) AS TotalBooks
FROM
    Books
GROUP BY
    PublicationYear
ORDER BY
    PublicationYear DESC;
________________________________________
9.2 Find the difference in days between borrow_date and return_date to calculate late return fines.
SQL
SELECT
    transaction_id,
    borrow_date,
    return_date,
    DATEDIFF(return_date, borrow_date) AS DaysBorrowed,
    CASE
        WHEN DATEDIFF(return_date, borrow_date) > 7 THEN (DATEDIFF(return_date, borrow_date) - 7) * 10
        ELSE 0.00
    END AS CalculatedFine
FROM
    Transactions
WHERE
    return_date IS NOT NULL;
________________________________________
9.3 Format borrow_date as DD-MM-YYYY.
SQL
SELECT
    transaction_id,
    DATE_FORMAT(borrow_date, '%d-%m-%Y') AS FormattedBorrowDate
FROM
    Transactions;
10. Use String Manipulation Functions
10.1 Convert all book titles to uppercase.
This uses the UPPER() function.
SQL
SELECT
    UPPER(title) AS UppercaseTitle,
    title AS OriginalTitle
FROM
    Books;
________________________________________
10.2 Trim whitespace from author names.
This uses the TRIM() function to clean data (typically used in an UPDATE).
SQL
UPDATE Authors
SET name = TRIM(name)
WHERE name LIKE '% %' OR name LIKE ' %' OR name LIKE '% ';
________________________________________
10.3 Replace missing email values with "Not Provided".
A. Data Retrieval (Temporary Display)
SQL
SELECT
    name,
    COALESCE(email, 'Not Provided') AS EmailStatus
FROM
    Members;


B. Data Update (Permanent Change)
SQL
UPDATE Authors
SET email = 'Not Provided'
WHERE email IS NULL OR email = '';

UPDATE Members
SET email = 'Not Provided'
WHERE email IS NULL OR email = '';

11. Implement Window Functions
11.1 Rank books based on the number of times they have been borrowed.
SQL
SELECT
    B.title,
    COUNT(T.book_id) AS TimesBorrowed,
    RANK() OVER (ORDER BY COUNT(T.book_id) DESC) AS BorrowRank
FROM
    Books B
JOIN
    Transactions T ON B.book_id = T.book_id
GROUP BY
    B.book_id, B.title
ORDER BY
    BorrowRank, B.title;
________________________________________
11.2 Show the cumulative number of books borrowed per member.
SQL
SELECT
    M.name AS MemberName,
    T.borrow_date,
    B.title AS BookTitle,
    SUM(1) OVER (
        PARTITION BY M.member_id  -- Restart count for each member
        ORDER BY T.borrow_date    -- Order by date to track cumulative progress
    ) AS CumulativeBorrowedCount
FROM
    Members M
JOIN
    Transactions T ON M.member_id = T.member_id
JOIN
    Books B ON T.book_id = B.book_id
ORDER BY
    M.name, T.borrow_date;
________________________________________
11.3 Display the moving average of books borrowed in the last 3 months.
SELECT
    DATE_FORMAT(borrow_date, '%Y-%m-01') AS BorrowMonth,
    COUNT(transaction_id) AS MonthlyBorrows,
    AVG(COUNT(transaction_id)) OVER (
        ORDER BY DATE_FORMAT(borrow_date, '%Y-%m-01') -- Order by month
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW      -- Average includes current month and 2 prior months
    ) AS MovingAverageBorrows
FROM
    Transactions
GROUP BY
    BorrowMonth
ORDER BY
    BorrowMonth;

12. Apply SQL CASE Expressions
12.1 Assign a Membership_Status column
Status	Condition
"Active"	Member has borrowed a book in the last 6 months.
"Inactive"	No books have been borrowed in the last 6 months.
SQL
SELECT
    M.name,
    T.LastBorrowDate,
    CASE
        WHEN T.LastBorrowDate IS NULL THEN 'Inactive'
        WHEN T.LastBorrowDate >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH) THEN 'Active'
        ELSE 'Inactive'
    END AS Membership_Status
FROM
    Members M
LEFT JOIN (
    SELECT
        member_id,
        MAX(borrow_date) AS LastBorrowDate
    FROM
        Transactions
    GROUP BY
        member_id
) T ON M.member_id = T.member_id
ORDER BY M.name;
________________________________________
12.2 Categorize books
Category	Condition
"New Arrival"	Published after 2020.
"Classic"	Published before 2000.
"Regular"	For others.
SELECT
    title,
    published_date,
    CASE
        WHEN YEAR(published_date) > 2020 THEN 'New Arrival'
        WHEN YEAR(published_date) < 2000 THEN 'Classic'
        ELSE 'Regular'
    END AS BookCategory
FROM
    Books
ORDER BY
    BookCategory, published_date DESC;





