# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project Overview

Smart College Resource Management System (SCRMS) is a Java EE web application built with Servlets, JSP, and MySQL. The system provides role-based access for Students, Faculty, and Admin users with features including attendance tracking, marks management, timetable scheduling, lab equipment monitoring, and AI-powered predictions using Weka ML library.

## Common Development Commands

### Building and Deployment
```bash
# Clean and compile the project
mvn clean compile

# Build WAR file for deployment
mvn clean package

# Skip tests during build (if needed)
mvn clean package -DskipTests

# Run Maven dependency check
mvn dependency:tree
```

### Database Setup
```bash
# Import database schema (requires MySQL running)
mysql -u root -p scrms < db/schema.sql

# Connect to database for manual queries
mysql -u root -p scrms
```

### Tomcat Deployment
```bash
# Deploy WAR to Tomcat webapps directory
cp target/scrms-0.1.0-SNAPSHOT.war $CATALINA_HOME/webapps/scrms.war

# Start/restart Tomcat
$CATALINA_HOME/bin/catalina.sh start
$CATALINA_HOME/bin/catalina.sh stop
```

## Architecture Overview

### Package Structure
- **`scrms.model`** - Entity classes (User, Student, Faculty) representing database tables
- **`scrms.dao`** - Data Access Objects for database operations (currently interfaces only)
- **`scrms.servlets`** - HTTP request handlers for different user roles and features
- **`scrms.ai`** - Machine learning predictors using Weka (PerformancePredictor, MaintenancePredictor)
- **`scrms.util`** - Utility classes including JDBCUtil for database connections

### Web Application Structure
- **`src/main/webapp/jsp/`** - JSP pages for different dashboards and login
- **`src/main/webapp/css/`** - Bootstrap-based styling
- **`src/main/webapp/js/`** - Client-side JavaScript with Chart.js integration
- **`WEB-INF/web.xml`** - Servlet mappings and configuration

### Database Schema
The application uses MySQL with tables for:
- User management (users, students, faculty)
- Academic data (attendance, marks, schedule)
- Lab resources (labs, equipment with status/usage tracking)
- AI predictions (performance and maintenance predictions)
- User feedback

### Authentication & Authorization
- Uses BCrypt for password hashing (via jbcrypt dependency)
- Session-based authentication with role-based redirects
- Three user roles: STUDENT, FACULTY, ADMIN with separate servlets

### AI/ML Integration
- Weka library integration for predictive analytics
- PerformancePredictor: Student performance based on attendance/marks
- MaintenancePredictor: Equipment maintenance scheduling
- Predictions stored in database with timestamps

## Key Configuration Files

### Database Configuration
- **`src/main/resources/db.properties`** - MySQL connection settings
- Default connection: `jdbc:mysql://localhost:3306/scrms`
- Update credentials before deployment

### Maven Configuration
- **Java 17** target with UTF-8 encoding
- **WAR packaging** for servlet container deployment
- Key dependencies: servlet-api, JSTL, MySQL connector, Weka, BCrypt, Gson

## Development Notes

### Current Implementation Status
- Basic servlet structure is in place with URL mappings
- Model classes are simple POJOs
- DAO interfaces defined but implementations are missing (marked with TODOs)
- AI predictors have placeholder logic, need Weka model integration
- Authentication flow is implemented but UserDAO injection is incomplete

### Common Development Tasks
When working with this codebase:

1. **Adding new features**: Follow the MVC pattern - create model classes, implement DAO interfaces, add servlets, and create corresponding JSPs

2. **Database changes**: Update `db/schema.sql` and corresponding model classes

3. **AI/ML features**: Implement actual Weka model training/loading in the ai package classes

4. **Frontend updates**: Modify JSP files and update CSS/JS in webapp directory

### Testing Approach
The project currently has no test framework configured. When adding tests, consider:
- Adding JUnit 5 dependency to pom.xml
- Creating integration tests for servlets using mock HTTP requests
- Unit tests for DAO implementations and AI predictors
- Database tests may require H2 or testcontainers

### Deployment Requirements
- Java 17+ runtime
- Tomcat 9+ or similar servlet container
- MySQL 8+ database server
- Configure `db.properties` with production database credentials