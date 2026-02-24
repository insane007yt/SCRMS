# Smart College Resource Management System (SCRMS)

Java EE (Servlets, JSP, JDBC, MySQL) full-stack app with Bootstrap UI and AI-powered prediction (Weka). Roles: Student, Faculty, Admin.

- Features: secure auth, attendance/marks (Classpro-like), timetable/resource scheduling, lab/equipment tracking, sustainability monitoring, AI predictions, Chart.js analytics.
- Tech: Servlets, JSP/JSTL, JDBC, MySQL, Weka, Bootstrap 5, Chart.js.
- Structure: `src/main/java/scrms/{model,dao,servlets,ai,util}`, `src/main/resources`, `src/main/webapp/{WEB-INF,jsp,css,js}`, `db/`.

## Setup
1. Configure `src/main/resources/db.properties` with your MySQL credentials.
2. Import `db/schema.sql` into MySQL.
3. Build with Maven (WAR) and deploy to a Servlet container (e.g., Tomcat 9+).
