#import "@preview/mmdr:0.2.2": mermaid

#set heading(numbering: "1.1. ")

#align(center)[
  #text(size: 24pt, weight: "bold")[
    Automated Grading System Proposal
  ]
]
#v(1em)

= Project Information

== Project Title
A microservices-based system for automated ASP.NET project evaluation using Docker Compose and Postman collections.

== Team Members
#table(
  columns: (auto, auto, auto),
  inset: 10pt,
  align: horizon,
  table.header([*Student ID*], [*Full Name*], [*Role*]),
  [SE192197], [Huỳnh Minh Khang], [Team Leader / Fullstack Developer],
  [SE192107], [Đặng Phương Nam], [Fullstack Developer],
  [SE183874], [Nguyễn Trần Gia Bảo], [Fullstack Developer],
)

= Project Overview

== Problem Statement
In software engineering courses, lecturers need an efficient way to distribute lab assignments, and evaluate ASP.NET projects consistently. Manual grading takes time, becomes difficult to scale, and often lacks consistency. Students also need a simple way to join the correct class and track their lab submissions and results.

== Proposed Solution
Build a microservices-based platform where:
- Lecturers create classes for a course.
- Students search for the class by name and join it.
- Each class contains multiple lab activities.
- Lecturers create lab using requirement PDF file and Postman collection JSON file.
- Students submit ASP.NET projects with a docker-compose.yml file.
- The system runs the submission in an isolated environment, executes the Postman tests, calculates the score, and returns the result.

== Target Users
- Students: join classes, submit labs, view scores and feedback.
- Lecturers: create classes, manage labs.
- Administrators: manage system users, view logs, and monitor evaluation services health.

= Function Requirements

== Student
- Register / login
- Search class by name
- Join class
- View labs in joined class
- Submit project ZIP + docker-compose.yml
- View score and result

== Lecturer
- Register / login
- Create class
- Create lab
- View student submissions
- View evaluation result
- Export evaluation result

== Admin

- Manage users
- View evaluations logs
- View evaluations service health

= Microservices Design
#table(
  columns: (auto, auto, auto),
  inset: 10pt,
  align: horizon,
  table.header([*Service Name*], [*Responsibilities*], [*Main APIs*]),
  [Identity Service], [Authentication, Authorization, User profile, Manage user], [Register, Login, Manage user],
  [Class Service],
  [Create classes, Manage class membership, Manage lab],
  [Create class, Search class, Join class, List members, Create lab, Update lab, Get lab details],

  [Submission Service],
  [Accept student submissions, Store files and submission metadata],
  [Submit project, Get submission, List history],

  [Evaluation Service],
  [Run Docker Compose, Execute Postman tests, Calculate score],
  [Evaluate submission, Get result, Re-evaluate],

  [Notification Service], [Send email notifications], [],
  [Admin Service], [Logs, Health monitoring], [View logs, Health status],
)

= Database Design

#image("asset/database-diagram.svg")

= Message Queue Design

*Message Broker*: RabbitMQ
#table(
  columns: (auto, auto, auto, auto),
  inset: 10pt,
  align: horizon,
  table.header([*Event Name*], [*Publisher*], [*Subscriber*], [*Purpose*]),
  [LabCreated], [Class Service], [Notification Service], [Notify class members about new lab],

  [LabUpdated], [Class Service], [Notification Service], [Lecturer changes lab details other than evaluation],

  [LabDueSoon],
  [Background Job / Lab Service],
  [Notification Service],
  [Notify students that the lab deadline is about to close],

  [SubmissionReceived], [Submission Service], [Evaluation Service], [Trigger automated evaluation],

  [EvaluationCompleted], [Evaluation Service], [Notification Service], [Notify student of result],
)

= Background Jobs
#table(
  columns: (auto, auto, auto),
  inset: 10pt,
  align: horizon,
  table.header([*Job Name*], [*Schedule*], [*Purpose*]),
  [Deadline Reminder Job], [Every hour], [Remind students about upcoming lab deadlines],

  [Submission Cleanup Job], [Daily], [Remove temporary files and expired containers],
)

= Security Design
== Authentication
- JWT access token
- Password hashing
- Secure token expiration

== Authorization Roles
- Student
  - Search and join class
  - View labs
  - Submit projects
  - View own results
- Lecturer
  - Create and manage classes
  - Create and manage labs
  - View student submissions
  - Review and override scores
- Admin
  - Manage users
  - View logs
  - Monitor system health

= User Interfaces
== Student Web Features
- Login and registration
- Class search
- Join class
- My classes page
- Lab list page
- Submission page
- Score and feedback page

== Lecturer Web Features
- Class management page
- Student list page
- Lab management page
- Submission review dashboard
- Grading result page

== Admin Web Features
- User management page
- View log page
- Evaluation services health page

= Technology Stack
== Backend
- ASP.NET Core Web API
- Entity Framework Core
- PostgreSQL

== Frontend
- React

== Messaging
- RabbitMQ

== Background Jobs
- Hangfire

== API Gateway
- Caddy

== Evaluation Tools
- Docker Compose
- Newman
- Postman Collection JSON

== Deployment
- Docker Compose

= Architecture Diagram

== System Architecture Diagram
#mermaid(
"
flowchart LR
    S[Student Web] --> C[API Gateway]
    L[Lecturer Web] --> C
    A[Admin Web] --> C

    C --> I[Identity Service]
    C --> CL[Class Service]
    C --> SU[Submission Service]
    C --> E[Evaluation Service]

    I --> P[(Database)]
    CL --> P
    SU --> P
    E --> P

    SU --> ST[(File Storage)]
    CL --> ST
    E --> ST

    SU --> R[(Job Queue)]
    CL --> R
    E --> R
"
)

== Microservices Diagram
#mermaid(
"
flowchart TB
    subgraph Gateway
        C[Caddy API Gateway]
    end

    subgraph Services
        I[Identity Service]
        CL[Class Service]
        SU[Submission Service]
        E[Evaluation Service]
    end

    subgraph Data
        P[(PostgreSQL)]
        ST[(S3)]
        R[(RabbitMQ)]
    end

    C --> I
    C --> CL
    C --> SU
    C --> E

    I --> P
    CL --> P
    SU --> P
    E --> P

    CL --> ST
    SU --> ST
    E --> ST

    SU --> R
    E --> R
    CL --> R
"
)

== Deployment Diagram
#mermaid(
"
flowchart TB
    subgraph Clients
        SW[Student Web]
        LW[Lecturer Web]
        AW[Admin Web]
    end

    subgraph Gateway
        GW[Caddy]
    end

    subgraph Services
        IS[Identity Service]
        CLS[Class Service]
        SS[Submission Service]
        ES[Evaluation Service]
    end

    subgraph Infra
        PG[(PostgreSQL)]
        RMQ[(RabbitMQ)]
        FS[(S3)]
    end

    SW --> GW
    LW --> GW
    AW --> GW

    GW --> IS
    GW --> CLS
    GW --> SS
    GW --> ES

    IS --> PG
    CLS --> PG
    SS --> PG
    ES --> PG

    CLS --> FS
    SS --> FS
    ES --> FS

    SS --> RMQ
    ES --> RMQ
    CLS --> RMQ
"
)

= Project Plan
== Sprint 1
- Requirement analysis
- Database design
- Authentication service
- Basic project structure
- Docker Compose deployment

== Sprint 2
- Class Service
- Class membership flow

== Sprint 3
- Submission Service
- Evaluation Service
- RabbitMQ integration
- Newman execution

== Sprint 4
- Frontend implementation
- Admin dashboard
- Testing

= Expected Deliverables
- Complete source code
- PostgreSQL database schema
- Docker Compose deployment
- API documentation
- ERD diagram
- Architecture diagrams
- Automated grading workflow
