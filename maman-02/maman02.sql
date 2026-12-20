--1
CREATE TABLE Product (
    pid INT PRIMARY KEY,
    pname VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    vegan BOOLEAN NOT NULL
);

CREATE TABLE Shop (
    license INT PRIMARY KEY,
    sname VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    address VARCHAR(150) NOT NULL,
    opened INT NOT NULL
);

CREATE TABLE Customer (
    cid INT PRIMARY KEY,
    cname VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    byear INT NOT NULL
);

CREATE TABLE Favorite (
    cid INT NOT NULL,
    pid INT NOT NULL,
    fdate DATE NOT NULL,
    PRIMARY KEY (cid, pid),
    FOREIGN KEY (cid) REFERENCES Customer(cid),
    FOREIGN KEY (pid) REFERENCES Product(pid)
);

CREATE TABLE Offers (
    license INT NOT NULL,
    pid INT NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price > 0),
    hours VARCHAR(50),
    PRIMARY KEY (license, pid),
    FOREIGN KEY (license) REFERENCES Shop(license),
    FOREIGN KEY (pid) REFERENCES Product(pid)
);

CREATE TABLE Orders (
    oid INT PRIMARY KEY,
    cid INT NOT NULL,
    license INT NOT NULL,
    odate DATE NOT NULL,
    total NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (total >= 0),
    FOREIGN KEY (cid) REFERENCES Customer(cid),
    FOREIGN KEY (license) REFERENCES Shop(license)
);

CREATE TABLE OrderItem (
    oid INT NOT NULL,
    pid INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    notes VARCHAR(255),
    PRIMARY KEY (oid, pid),
    FOREIGN KEY (oid) REFERENCES Orders(oid),
    FOREIGN KEY (pid) REFERENCES Product(pid)
);

--2
CREATE OR REPLACE FUNCTION trigf1()
RETURNS TRIGGER
AS $$
DECLARE
    item_price NUMERIC(10, 2);
    shop_license INT;
BEGIN
    SELECT o.license
    INTO shop_license
    FROM Orders o
    WHERE o.oid = NEW.oid;

    SELECT off.price
    INTO item_price
    FROM Offers off
    WHERE off.license = shop_license
      AND off.pid = NEW.pid;

    UPDATE Orders
    SET total = COALESCE(total, 0) + (NEW.quantity * item_price)
    WHERE oid = NEW.oid;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_order_total
AFTER INSERT ON OrderItem
FOR EACH ROW
EXECUTE FUNCTION trigf1();

--3
INSERT INTO Product VALUES
(1, 'Classic Shake', 'shakes', FALSE),
(2, 'Oat Matcha Shake', 'shakes', TRUE),
(3, 'Falafel Pita', 'food', TRUE),
(4, 'Espresso', 'drinks', TRUE);

INSERT INTO Shop VALUES
(101, 'ShakeStop', 'Tel Aviv', 'Dizengoff 50', 2024),
(102, 'GreenBite', 'Tel Aviv', 'Rothschild 12', 2025),
(103, 'OldCorner', 'Haifa', 'Herzl 8', 2021);

INSERT INTO Customer VALUES
(1, 'Dana Levi', '0501111111', 2007),
(2, 'Noam Cohen', '0502222222', 2008),
(3, 'Yael Mizrahi', '0503333333', 1998);

INSERT INTO Favorite VALUES
(1, 3, '2026-05-01'),
(2, 1, '2026-05-10'),
(3, 4, '2026-06-01');

INSERT INTO Offers VALUES
(101, 1, 24.00, '08:00-22:00'),
(101, 2, 28.00, '08:00-22:00'),
(102, 2, 30.00, '09:00-20:00'),
(102, 3, 35.00, '09:00-21:00'),
(103, 4, 12.00, '07:00-18:00');

INSERT INTO Orders VALUES
(1001, 1, 101, '2026-06-05', 0),
(1002, 1, 101, '2026-06-12', 0),
(1003, 1, 102, '2026-06-18', 0),
(1004, 1, 101, '2026-06-20', 0),
(1005, 1, 102, '2026-06-25', 0),
(1006, 2, 101, '2026-06-03', 0),
(1007, 3, 103, '2026-05-15', 0);

INSERT INTO OrderItem VALUES
(1001, 1, 2, NULL),
(1002, 2, 1, 'less ice'),
(1003, 3, 1, NULL),
(1004, 1, 1, NULL),
(1005, 2, 2, NULL),
(1006, 1, 1, NULL),
(1007, 4, 2, NULL);

--4
SELECT o.cid, SUM(o.total) AS total_amount
FROM Orders o
WHERE EXTRACT(YEAR FROM o.odate) = EXTRACT(YEAR FROM CURRENT_DATE)
  AND EXTRACT(MONTH FROM o.odate) = 6
GROUP BY o.cid;

--5
SELECT DISTINCT s.sname, s.city
FROM Shop s
JOIN Offers off ON s.license = off.license
JOIN Product p ON off.pid = p.pid
WHERE p.category = 'shakes';

--6
SELECT p.pid, p.pname, AVG(off.price) AS avg_price
FROM Product p
JOIN Offers off ON p.pid = off.pid
GROUP BY p.pid, p.pname;

--7
SELECT c.cid, c.cname
FROM Customer c
JOIN Orders o ON c.cid = o.cid
WHERE NOT EXISTS (
    SELECT 1
    FROM Orders o2
    JOIN OrderItem oi ON o2.oid = oi.oid
    JOIN Favorite f ON f.cid = c.cid AND f.pid = oi.pid
    WHERE o2.cid = c.cid
)
GROUP BY c.cid, c.cname
HAVING COUNT(DISTINCT o.oid) >= 5;

--8
SELECT off.pid
FROM Offers off
WHERE NOT EXISTS (
    SELECT 1
    FROM OrderItem oi
    WHERE oi.pid = off.pid
)
GROUP BY off.pid
HAVING COUNT(DISTINCT off.license) >= ALL (
    SELECT COUNT(DISTINCT off2.license)
    FROM Offers off2
    WHERE NOT EXISTS (
        SELECT 1
        FROM OrderItem oi2
        WHERE oi2.pid = off2.pid
    )
    GROUP BY off2.pid
);

--9
SELECT c.cid, c.cname
FROM Customer c
JOIN Orders o ON c.cid = o.cid
WHERE c.byear > 2005
GROUP BY c.cid, c.cname
HAVING SUM(o.total) >= ALL (
    SELECT SUM(o2.total)
    FROM Customer c2
    JOIN Orders o2 ON c2.cid = o2.cid
    WHERE c2.byear > 2005
    GROUP BY c2.cid
);

--10
SELECT p.pid, p.pname
FROM Product p
WHERE p.category = 'shakes'
  AND NOT EXISTS (
      SELECT 1
      FROM Shop s
      WHERE s.opened > 2023
        AND NOT EXISTS (
            SELECT 1
            FROM Offers off
            WHERE off.license = s.license
              AND off.pid = p.pid
        )
  );