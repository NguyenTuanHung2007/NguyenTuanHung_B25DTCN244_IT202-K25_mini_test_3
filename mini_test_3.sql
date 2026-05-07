CREATE DATABASE StudentDB;
USE StudentDB;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Chèn dữ liệu mẫu
INSERT INTO Department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');

INSERT INTO Course (CourseID, CourseName, Credits) VALUES
('CS101', 'Introduction to Programming', 3),
('DB201', 'Database Systems', 4),
('MGT11', 'Principles of Management', 3),
('ACC01', 'Financial Accounting', 3),
('MAT01', 'Advanced Mathematics', 3);

INSERT INTO Enrollment (StudentID, CourseID, Score) VALUES
('S00001', 'CS101', 8.5),
('S00001', 'DB201', 7.0),
('S00002', 'CS101', 9.0),
('S00002', 'MAT01', 6.5),
('S00005', 'CS101', 7.5),
('S00005', 'DB201', 9.5),
('S00008', 'MAT01', 8.0),

('S00003', 'MGT11', 8.0),
('S00003', 'MAT01', 7.5),
('S00006', 'MGT11', 5.5),
('S00006', 'ACC01', 6.0),

('S00004', 'ACC01', 9.0),
('S00004', 'MAT01', 4.5),
('S00007', 'ACC01', 7.0),
('S00007', 'MGT11', 8.5);


-- Tạo View ViewStudentBasic hiển thị: StudentID, FullName, và DeptName. Sau đó viết lệnh truy vấn toàn bộ dữ liệu từ View này.
CREATE VIEW ViewStudentBasic AS (
	SELECT s.StudentId, s.FullName, d.DeptName FROM Student AS s
    INNER JOIN Department AS d
    ON d.DeptId = s.DeptId
);

-- Tạo một Regular Index tên là idxFullName cho cột FullName của bảng Student.
CREATE INDEX idxFullName ON Student (FullName);

-- Viết Stored Procedure GetStudentsIT (không có tham số).
-- Chức năng: Hiển thị toàn bộ sinh viên thuộc khoa "Information Technology" trong bảng Student kết hợp với DeptName từ bảng Department.

DELIMITER // 
	CREATE PROCEDURE GetStudentsIT ()
	BEGIN
		SELECT s.* FROM Student AS s
		INNER JOIN Department AS d
		ON d.DeptId = s.DeptId
        WHERE DeptName = 'Information Technology';
    END
// DELIMITER ;

CALL GetStudentsIT ();

--  Tạo View ViewStudentCountByDept hiển thị: DeptName, TotalStudents (số lượng sinh viên của mỗi khoa).
CREATE VIEW ViewStudentCountByDept AS (
	SELECT d.DeptName, COUNT(d.DeptId) AS TotalStudents 
    FROM Student AS s
    INNER JOIN Department AS d
    ON s.DeptId = d.DeptId
    GROUP BY d.DeptName
);
-- Từ View trên, viết truy vấn hiển thị khoa có nhiều sinh viên nhất.
SELECT DeptName FROM ViewStudentCountByDept
ORDER BY TotalStudents DESC
LIMIT 1;

-- Viết Stored Procedure GetTopScoreStudent với tham số: IN varCourseID VARCHAR(6).
-- Chức năng: Hiển thị sinh viên có điểm cao nhất trong môn học được truyền vào.
DELIMITER // 
	CREATE PROCEDURE GetTopScoreStudent (
		IN varCourseID VARCHAR(6)
    )
	BEGIN
		SELECT s.*, e.Score FROM Enrollment AS e
        INNER JOIN Student AS s
        ON e.StudentId = s.StudentId
        INNER JOIN Course AS c
        ON e.CourseId = c.CourseId
        WHERE e.CourseId = varCourseId
        ORDER BY e.Score DESC
        LIMIT 1;
    END
//DELIMITER ;

CALL GetTopScoreStudent('DB201');

-- Tạo VIEW: Tạo View ViewITEnrollmentDB hiển thị các sinh viên thuộc khoa IT đăng ký môn DB201. View phải có ràng buộc WITH CHECK OPTION.
CREATE VIEW ViewITEnrollmentDB AS (
	SELECT s.* FROM Enrollment AS e
	INNER JOIN Student AS s
	ON e.StudentId = s.StudentId
	INNER JOIN Course AS c
	ON e.CourseId = c.CourseId
	INNER JOIN Department AS d
    ON s.DeptId = d.DeptId
    WHERE s.DeptId = 'IT' AND e.CourseId = 'DB201'
)
WITH CHECK OPTION;

SELECT * FROM ViewITEnrollmentDB;

-- Viết Stored Procedure: Tạo thủ tục UpdateScoreITDB với các tham số:
-- IN varStudentID VARCHAR(6)
-- INOUT inoutNewScore DECIMAL(4,2)
-- Xử lý: Nếu inoutNewScore > 10 → gán lại = 10. Thực hiện cập nhật điểm thông qua View ViewITEnrollmentDB.

DELIMITER // 
	CREATE PROCEDURE UpdateScoreITDB (
		IN varStudentID VARCHAR(6),
        INOUT inoutNewScore DECIMAL(4,2)
    )
    BEGIN
		IF inoutNewScore > 10 THEN
			SET inoutNewScore = 10;
		END IF;
        
        UPDATE ViewITEnrollmentDB
		SET Score = inoutNewScore
		WHERE StudentId = varStudentID;
    END
//DELIMITER ;

-- GỌI THỦ TỤC: Viết lệnh CALL để kiểm tra thủ tục:
-- Khai báo biến session để nhận giá trị INOUT.
-- Gọi thủ tục để cập nhật điểm cho một sinh viên bất kỳ thuộc khoa IT.
-- Sau khi gọi: Hiển thị lại giá trị điểm mới và kiểm tra dữ liệu trong View ViewITEnrollmentDB.

SET @session = 9.99;
CALL UpdateScoreITDB('S00005', @session);
SELECT @session;
SELECT * FROM ViewITEnrollmentDB WHERE StudentId = 'S00005';
