CREATE DATABASE buoi7_kha_1;

CREATE SCHEMA session7;

SET search_path to session7;

CREATE TABLE book
(
    book_id     SERIAL PRIMARY KEY,
    title       VARCHAR(255),
    author      VARCHAR(100),
    genre       VARCHAR(50),
    price       DECIMAL(10, 2),
    description TEXT,
    create_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO book (title, author, genre, price, description)
SELECT 'Book ' || gs,
       CASE
           WHEN gs % 10 = 0 THEN 'J.K. Rowling'
           WHEN gs % 10 = 1 THEN 'J.R.R. Tolkien'
           WHEN gs % 10 = 2 THEN 'George R.R. Martin'
           WHEN gs % 10 = 3 THEN 'Stephen King'
           ELSE 'Author ' || gs
           END,
       CASE
           WHEN gs % 4 = 0 THEN 'Fantasy'
           WHEN gs % 4 = 1 THEN 'Technology'
           WHEN gs % 4 = 2 THEN 'Education'
           ELSE 'Mystery'
           END,
       (random() * 1000000)::numeric(10, 2),
       'Description of book ' || gs
FROM generate_series(1, 500000) gs;



-- 1 .Tạo các chỉ mục phù hợp để tối ưu truy vấn sau:
-- 2.So sánh thời gian truy vấn trước và sau khi tạo Index (dùng EXPLAIN ANALYZE)
EXPLAIN ANALYSE
SELECT *
FROM book
WHERE author ILIKE '%Rowling%';

CREATE INDEX idx_book_author ON book (author);
Drop INDEX idx_book_author;

EXPLAIN ANALYSE
SELECT *
FROM book
WHERE genre = 'Fantasy';
CREATE INDEX idx_book_genre ON book (genre);
-- 3.Thử nghiệm các loại chỉ mục khác nhau:
-- B-tree cho genre
-- GIN cho title hoặc description (phục vụ tìm kiếm full-text)
-- Trước index
EXPLAIN ANALYSE
SELECT *
FROM book
WHERE description ILIKE '%100000%';
CREATE INDEX idx_book_search ON book USING gin (to_tsvector('english', title || ' ' || book.description));
DROP INDEX idx_book_search;
-- 4.Tạo một Clustered Index (sử dụng lệnh CLUSTER) trên bảng book theo cột genre và kiểm tra sự khác biệt trong hiệu suất
CREATE INDEX idx_book_genre_cluster
    ON book (genre);

CLUSTER book
    USING idx_book_genre_cluster;

ANALYZE book;

EXPLAIN ANALYZE
SELECT *
FROM book
WHERE genre = 'Fantasy';
