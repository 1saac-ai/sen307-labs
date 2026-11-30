-- VUA-SEN307 Database Systems - Week 8 Practical
-- Lab 6: Aggregate Functions, Grouping and Subqueries
-- Awe Akindeji Isaac Vug/sen/24/11540

USE sen307_11540;


-- TASK 1: Count students enrolled in each course, including courses with zero students.
SELECT c.course_title, COUNT(e.student_id) AS total_students
FROM Course c
LEFT JOIN Enrolment e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_title
ORDER BY total_students DESC;

-- TASK 2: Courses with more than 3 students.
SELECT c.course_title, COUNT(e.student_id) AS total_students
FROM Course c
LEFT JOIN Enrolment e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_title
HAVING COUNT(e.student_id) > 3;

-- TASK 2 (try threshold 5): change > 3 to > 5 and run again.
-- TASK 2 (try threshold 7): change > 3 to > 7 and run again.

-- TASK 3: Average number of courses taken per student, including students with zero courses.
SELECT ROUND(AVG(course_count), 2) AS average_courses_per_student
FROM (
    SELECT s.student_id, COUNT(e.course_id) AS course_count
    FROM Student s
    LEFT JOIN Enrolment e ON s.student_id = e.student_id
    GROUP BY s.student_id
) AS per_student;

-- TASK 4: Students who are not enrolled in any course (non-correlated subquery).
SELECT s.student_id, s.matric_no, s.full_name
FROM Student s
WHERE s.student_id NOT IN (SELECT student_id FROM Enrolment)
ORDER BY s.full_name;

-- TASK 5: For each department, student(s) with the highest enrolment count.
-- Ties are included. Correlated subquery compares each student to the maximum
-- enrolment count of students belonging to the same department.
SELECT d.dept_name, s.full_name,
       (SELECT COUNT(*) FROM Enrolment e WHERE e.student_id = s.student_id) AS courses
FROM Student s
JOIN Department d ON s.dept_id = d.dept_id
WHERE (SELECT COUNT(*) FROM Enrolment e WHERE e.student_id = s.student_id)
      = (
          SELECT MAX(student_course_count)
          FROM (
              SELECT s2.student_id, COUNT(e2.course_id) AS student_course_count
              FROM Student s2
              LEFT JOIN Enrolment e2 ON s2.student_id = e2.student_id
              WHERE s2.dept_id = s.dept_id
              GROUP BY s2.student_id
          ) AS department_counts
      )
ORDER BY d.dept_name, s.full_name;
