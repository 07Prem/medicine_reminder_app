# -*- coding: utf-8 -*-
"""
Full SRS Document Construction Script for Medicine Reminder App.
Generates D:\MU\CPMAD\Project\Medicine_Reminder_App_SRS.docx
and converts it to D:\MU\CPMAD\Project\Medicine_Reminder_App_SRS.pdf.
"""

import os
import sys
import docx
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT

from srs_builder_helpers import (
    set_cell_background,
    set_cell_margins,
    set_table_borders,
    add_header_footer,
    add_styled_heading,
    add_styled_paragraph,
    add_callout,
    add_diagram_figure,
    create_table,
    add_requirement_box,
)

def build_srs():
    print("Initializing document...")
    doc = Document()
    add_header_footer(doc)

    # ---------------------------------------------------------
    # COVER / TITLE PAGE
    # ---------------------------------------------------------
    p_inst = doc.add_paragraph()
    p_inst.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_inst.paragraph_format.space_before = Pt(36)
    p_inst.paragraph_format.space_after = Pt(4)
    r_inst = p_inst.add_run("[DEPARTMENT OF COMPUTER SCIENCE & ENGINEERING / APPLICATIONS]\n[INSTITUTION / UNIVERSITY NAME PLACEHOLDER]")
    r_inst.font.name = "Calibri"
    r_inst.font.size = Pt(11)
    r_inst.font.bold = True
    r_inst.font.color.rgb = RGBColor(70, 70, 70)

    p_course = doc.add_paragraph()
    p_course.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_course.paragraph_format.space_after = Pt(36)
    r_course = p_course.add_run("Course: Cross-Platform Mobile Application Development (CPMAD)\nAcademic Year 2025–2026")
    r_course.font.name = "Calibri"
    r_course.font.size = Pt(10)
    r_course.font.italic = True
    r_course.font.color.rgb = RGBColor(100, 100, 100)

    p_title = doc.add_paragraph()
    p_title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_title.paragraph_format.space_before = Pt(24)
    p_title.paragraph_format.space_after = Pt(8)
    r_title = p_title.add_run("SOFTWARE REQUIREMENTS SPECIFICATION\n(SRS)")
    r_title.font.name = "Calibri"
    r_title.font.size = Pt(24)
    r_title.font.bold = True
    r_title.font.color.rgb = RGBColor(31, 73, 125)

    p_sub = doc.add_paragraph()
    p_sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_sub.paragraph_format.space_after = Pt(48)
    r_sub = p_sub.add_run("Medicine Reminder App\nA Local-First Medication Adherence & Smart Prescription Assistant")
    r_sub.font.name = "Calibri"
    r_sub.font.size = Pt(14)
    r_sub.font.color.rgb = RGBColor(184, 92, 56) # Terracotta Brand Color

    # Metadata Block Table
    meta_table = doc.add_table(rows=6, cols=2)
    meta_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    set_table_borders(meta_table, color="CCCCCC")
    meta_data = [
        ("Document Title:", "Software Requirements Specification (IEEE Std 830-1998 Format)"),
        ("Project Name:", "Medicine Reminder Mobile Application"),
        ("Prepared By:", "[Student Name Placeholder] (Student ID: [Student ID / Roll No.])"),
        ("Project Supervisor:", "[Faculty Advisor / Project Guide Name Placeholder]"),
        ("Document Version:", "Version 1.0.0 (Release Build Baseline)"),
        ("Date of Submission:", "October 12, 2026"),
    ]
    for idx, (lbl, val) in enumerate(meta_data):
        row = meta_table.rows[idx]
        c0, c1 = row.cells[0], row.cells[1]
        c0.width = Inches(2.0)
        c1.width = Inches(4.27)
        c0.text = lbl
        c1.text = val
        set_cell_background(c0, "F4F6F9")
        set_cell_background(c1, "FFFFFF")
        set_cell_margins(c0, top=60, bottom=60, left=100, right=100)
        set_cell_margins(c1, top=60, bottom=60, left=100, right=100)
        c0.paragraphs[0].runs[0].font.name = "Calibri"
        c0.paragraphs[0].runs[0].font.size = Pt(9.5)
        c0.paragraphs[0].runs[0].font.bold = True
        c0.paragraphs[0].runs[0].font.color.rgb = RGBColor(31, 73, 125)
        c1.paragraphs[0].runs[0].font.name = "Calibri"
        c1.paragraphs[0].runs[0].font.size = Pt(9.5)

    doc.add_page_break()

    # ---------------------------------------------------------
    # REVISION HISTORY & TABLE OF CONTENTS
    # ---------------------------------------------------------
    add_styled_heading(doc, "Document Revision History", level=1)
    rev_headers = ["Version", "Primary Date", "Document Status / Change Description", "Author / Reviewer"]
    rev_rows = [
        ["0.1.0", "2026-09-10", "Initial draft of system features, functional scope, and entity outlines.", "[Student Name]"],
        ["0.5.0", "2026-09-25", "Integrated SQLite schema, exact local alarm triggers, and UI screen flows.", "[Student Name]"],
        ["0.9.0", "2026-10-05", "Incorporated Smart Scanner OCR specifications, pharmaceutical catalogue, and PHP schemas.", "[Student Name]"],
        ["1.0.0", "2026-10-12", "Final college project submission baseline with complete IEEE sections and diagrams.", "[Student Name]"],
    ]
    create_table(doc, rev_headers, rev_rows, [0.8, 1.1, 3.17, 1.2])

    add_styled_heading(doc, "Table of Contents", level=1)
    toc_text = [
        ("1. Introduction", "1.1 Purpose, 1.2 Scope, 1.3 Intended Audience, 1.4 Document Conventions, 1.5 Definitions & Acronyms, 1.6 References"),
        ("2. Overall Description", "2.1 Product Perspective, 2.2 Objectives, 2.3 Product Functions, 2.4 User Classes, 2.5 Operating Environment, 2.6 Constraints, 2.7 Assumptions"),
        ("3. System Features & Functional Requirements", "FR-01 through FR-20 (Authentication, Medicine Management, Alarms, Logs, OCR, Themes, Family Sharing)"),
        ("4. External Interface Requirements", "4.1 User Interfaces, 4.2 Hardware Interfaces, 4.3 Software Interfaces, 4.4 Communication Interfaces, 4.5 Permissions"),
        ("5. Non-Functional Requirements", "NFR-01 through NFR-09 (Performance, Reliability, Security, Usability, Maintainability, Compatibility, Scalability, Integrity, Availability)"),
        ("6. Use Cases", "UC-01 through UC-12 Detailed Specifications, Flows, Actors, and Mappings"),
        ("7. Data Requirements", "SQLite Local Tables, SharedPreferences Store, Proposed MySQL Backend Schema, Data Retention"),
        ("8. System Architecture", "Presentation, State Management, Repository Pattern, Core Services, Local Persistence, Cloud Architecture"),
        ("9. Business Rules and Constraints", "BR-01 through BR-07 Minimum Identification, Exact Alarms, Cascade Purging, Non-Invention Policy"),
        ("10. Error Handling and Exceptional Conditions", "Database Corruption Recovery, Alarm Permission Rejection, OCR Fallback, File Storage Isolation"),
        ("11. Security, Privacy, and Backup Considerations", "On-Device Sandboxing, Medical Data Privacy, Token Storage, Proposed Cloud Transit Security"),
        ("12. Requirements Traceability Matrix (RTM)", "Complete Traceability Table: Business Goals -> FR IDs -> Use Cases -> Source Code -> Test Cases"),
        ("13. Acceptance Criteria and Testing Overview", "Testing Strategy, TC-01 through TC-15 Concrete Test Cases"),
        ("14. Limitations and Future Enhancements", "Implemented Core vs Planned In-Progress Features vs Future Roadmap"),
        ("15. Appendices", "Appendix A: Glossary, Appendix B: Requirement ID Index, Appendix C: Technical Implementation Notes"),
    ]
    toc_table = doc.add_table(rows=len(toc_text), cols=2)
    set_table_borders(toc_table, color="E0E0E0")
    for idx, (sec_title, sec_sub) in enumerate(toc_text):
        row = toc_table.rows[idx]
        row.cells[0].width = Inches(2.2)
        row.cells[1].width = Inches(4.07)
        row.cells[0].text = sec_title
        row.cells[1].text = sec_sub
        set_cell_background(row.cells[0], "F9FBFC")
        set_cell_background(row.cells[1], "FFFFFF")
        set_cell_margins(row.cells[0], top=40, bottom=40, left=80, right=80)
        set_cell_margins(row.cells[1], top=40, bottom=40, left=80, right=80)
        p0 = row.cells[0].paragraphs[0]
        p0.runs[0].font.name = "Calibri"
        p0.runs[0].font.size = Pt(9.0)
        p0.runs[0].font.bold = True
        p0.runs[0].font.color.rgb = RGBColor(31, 73, 125)
        p1 = row.cells[1].paragraphs[0]
        p1.runs[0].font.name = "Calibri"
        p1.runs[0].font.size = Pt(8.5)
        p1.runs[0].font.color.rgb = RGBColor(90, 90, 90)

    doc.add_page_break()

    # ---------------------------------------------------------
    # SECTION 1: INTRODUCTION
    # ---------------------------------------------------------
    add_styled_heading(doc, "1. Introduction", level=1)
    
    add_styled_heading(doc, "1.1 Purpose", level=2)
    add_styled_paragraph(doc, 
        "This Software Requirements Specification (SRS) document details the complete functional and non-functional requirements for the Medicine Reminder App, developed as part of the Cross-Platform Mobile Application Development (CPMAD) curriculum. The document provides an unambiguous technical reference for students, faculty evaluators, mobile software engineers, and quality assurance testers. It covers the current implementation baseline built with the Flutter framework and SQLite, as well as the architectural specifications for planned cloud extensions involving a PHP REST backend and MySQL database."
    )

    add_styled_heading(doc, "1.2 Scope", level=2)
    add_styled_paragraph(doc, 
        "The Medicine Reminder App is a mobile-first, privacy-conscious digital health utility designed to help patients manage daily prescription regimens, adhere strictly to scheduled dosages, and log their medication intake history. The system operates primarily as an offline-first mobile client, storing medicine records, reminder schedules, and dosage history locally on the device using SQLite and SharedPreferences. Scheduled alerts are dispatched autonomously via the host operating system's native exact alarm manager, guaranteeing punctuality even in the absence of internet connectivity."
    )
    add_styled_paragraph(doc,
        "In addition to manual data entry, the system incorporates an assistive Smart Scanner feature that leverages local optical character recognition and pharmaceutical catalogue matching to extract medication names, strengths, dosage forms, clinical frequencies, and durations directly from physical medicine packaging or doctor's prescriptions. The scope also specifies boundary designs for planned external authentication integrations (Social OAuth, Mobile SMS OTP) and a caregiver-oriented Family Sharing module, explicitly distinguishing between features currently implemented and those planned for future server synchronization."
    )

    add_styled_heading(doc, "1.3 Intended Audience", level=2)
    add_styled_paragraph(doc,
        "This specification is intended for the following primary stakeholder groups:"
    )
    add_styled_paragraph(doc, "• Academic Evaluators and Faculty Mentors: To assess software engineering rigor, architectural soundess, traceability, and implementation accuracy according to college project standards.")
    add_styled_paragraph(doc, "• Cross-Platform Mobile Developers: To guide ongoing enhancement, maintenance, and refactoring of Flutter client components, providers, and local database services.")
    add_styled_paragraph(doc, "• Backend and API Engineers: To implement and verify REST endpoints, MySQL database schemas, and server-side OCR connectors specified in the architecture boundary.")
    add_styled_paragraph(doc, "• Software Quality Assurance Testers: To construct comprehensive test plans, unit test suites, integration test scripts, and acceptance verification criteria.")

    add_styled_heading(doc, "1.4 Document Conventions", level=2)
    add_styled_paragraph(doc,
        "This document follows the IEEE Std 830-1998 Recommended Practice for Software Requirements Specifications. The following typographical and priority conventions are maintained throughout:"
    )
    add_styled_paragraph(doc, "• Requirement Identifiers: Functional requirements are tagged with unique identifiers (FR-01 through FR-20); Non-Functional Requirements use NFR-01 through NFR-09; Use Cases use UC-01 through UC-12; Test Cases use TC-01 through TC-15; Business Rules use BR-01 through BR-07.")
    add_styled_paragraph(doc, "• Priority Ratings: Requirements are classified into High (essential core functionality), Medium (supporting productivity features), and Low (optional enhancements and proposed future extensions).")
    add_styled_paragraph(doc, "• Implementation Distinctions: Features currently implemented in the local Flutter/SQLite codebase are explicitly separated from proposed or planned features requiring remote server infrastructure.")

    add_styled_heading(doc, "1.5 Definitions, Acronyms, and Abbreviations", level=2)
    def_headers = ["Term / Acronym", "Full Expansion", "Engineering Definition & Context"]
    def_rows = [
        ["SRS", "Software Requirements Specification", "Formal document describing system behavior, capabilities, and constraints."],
        ["CPMAD", "Cross-Platform Mobile Application Development", "Academic course curriculum focused on multi-platform mobile technologies."],
        ["SQLite", "Structured Query Language Lite", "Lightweight, serverless, self-contained relational database embedded on client."],
        ["REST", "Representational State Transfer", "Stateless client-server architecture communicating over HTTP with JSON payloads."],
        ["OCR", "Optical Character Recognition", "Electronic conversion of typed or handwritten text images into machine-encoded text."],
        ["ACID", "Atomicity, Consistency, Isolation, Durability", "Relational database transaction properties guaranteeing reliable data operations."],
        ["BLOB", "Binary Large Object", "Database data type used for storing raw binary byte arrays (e.g., image files)."],
        ["OD", "Omni Die (Once daily)", "Latin clinical prescription abbreviation instructing dosage once every 24 hours."],
        ["BD / BID", "Bis in Die (Twice daily)", "Latin clinical abbreviation instructing dosage two times per day."],
        ["TDS / TID", "Ter Die Sumendum (Three times daily)", "Latin clinical prescription abbreviation instructing dosage three times per day."],
        ["QID", "Quater in Die (Four times daily)", "Latin clinical abbreviation instructing dosage four times per day."],
        ["SOS", "Si Opus Sit (As needed)", "Clinical prescription abbreviation instructing intake only when symptom emerges."],
        ["HS", "Hora Somni (At bedtime)", "Clinical prescription abbreviation instructing intake immediately prior to sleep."],
    ]
    create_table(doc, def_headers, def_rows, [1.1, 1.8, 3.37])

    add_styled_heading(doc, "1.6 References", level=2)
    add_styled_paragraph(doc, "1. IEEE Std 830-1998: IEEE Recommended Practice for Software Requirements Specifications, IEEE Computer Society, 1998.")
    add_styled_paragraph(doc, "2. Flutter Framework Architecture and Dart Language Specification, Google LLC, 2024. Available: https://docs.flutter.dev/")
    add_styled_paragraph(doc, "3. Android Developers Guide: Exact Alarm Scheduling and Battery Optimization (Android 12+ API 31+), Google LLC, 2024. Available: https://developer.android.com/training/scheduling/alarms")
    add_styled_paragraph(doc, "4. SQLite Database Engine Specification and Pragma Directives, SQLite Development Team. Available: https://www.sqlite.org/docs.html")
    add_styled_paragraph(doc, "5. Material Design 3 Design System Guidelines, Google Design, 2023. Available: https://m3.material.io/")

    # ---------------------------------------------------------
    # SECTION 2: OVERALL DESCRIPTION
    # ---------------------------------------------------------
    add_styled_heading(doc, "2. Overall Description", level=1)

    add_styled_heading(doc, "2.1 Product Perspective", level=2)
    add_styled_paragraph(doc,
        "The Medicine Reminder App is an autonomous personal health management client. In its current release baseline, the app functions as a self-contained mobile system on Android and iOS devices, with secondary support for Web platforms. The client manages its entire data lifecycle on the host device. A planned second phase introduces a companion PHP 8.1 REST backend paired with MySQL 8.0, designed to enable multi-device synchronization, caregiver visibility, and cloud-assisted OCR recognition."
    )

    add_diagram_figure(doc, "fig01_context.png", "1", "System Context Diagram", 
        "High-level contextual boundary illustrating interactions between the user, physical camera sensor, local operating system alarm manager, embedded SQLite storage, and planned cloud API.",
        width_inches=5.8
    )

    add_styled_heading(doc, "2.2 Product Objectives", level=2)
    add_styled_paragraph(doc,
        "The primary software engineering objectives of this project are:"
    )
    add_styled_paragraph(doc, "• Guarantee Punctual Medication Adherence: Provide dependable, exact-time audio and visual reminders that fire deterministically even when the device is locked, idle, or rebooted.")
    add_styled_paragraph(doc, "• Minimize User Data Entry Friction: Facilitate rapid medication scheduling through auto-complete querying of a curated pharmaceutical catalogue and assistive camera OCR scanning of physical medicine boxes and doctor prescriptions.")
    add_styled_paragraph(doc, "• Deliver Visual Daily Accountability: Display an intuitive real-time progress indicator representing today's taken versus pending doses, alongside historical log filtering.")
    add_styled_paragraph(doc, "• Preserve Data Privacy and Independence: Ensure that all essential reminder and tracking operations function autonomously without mandatory remote server connectivity or cloud data exposure.")

    add_styled_heading(doc, "2.3 Product Functions Summary", level=2)
    add_styled_paragraph(doc,
        "The core functionality of the system is divided into six functional subsystems:"
    )
    add_styled_paragraph(doc, "1. User Account & Session Management: Client-side registration, credentials validation, persistent session states via SharedPreferences, and logout capabilities.")
    add_styled_paragraph(doc, "2. Medication Profile Management: Full CRUD operations for medicines, supporting dosage form, frequency, customized alarm intervals, course duration dates, quantities, special instructions, and attached photos.")
    add_styled_paragraph(doc, "3. Notification Scheduling Engine: Timezone-aware exact alarm registration using native Android notification channels and reboot broadcast receivers.")
    add_styled_paragraph(doc, "4. Dosage Tracking & Adherence History: Logging of daily doses (taken, skipped, missed) with timestamped records, completion percentages, and multi-criteria date and status filtering.")
    add_styled_paragraph(doc, "5. Smart Packaging & Prescription Scanner: Image pre-processing, regex-based strength extraction, clinical frequency translation (OD, BD, TDS, etc.), catalogue matching, and review editing.")
    add_styled_paragraph(doc, "6. UI Customization & Danger Zone Maintenance: Dynamic switching between warm Light and Dark themes, alarm audio selection, and granular history or complete data reset tools.")

    add_diagram_figure(doc, "fig02_architecture.png", "2", "System Architecture Diagram",
        "Layered software architecture highlighting Presentation Layer (Widgets & Screens), State Management (Provider), Repository, Core Services, Local Storage, and Proposed Cloud Tier.",
        width_inches=5.8
    )

    add_styled_heading(doc, "2.4 User Classes and Characteristics", level=2)
    add_styled_paragraph(doc,
        "The system accommodates three distinct user categories with varying technical capabilities:"
    )
    add_styled_paragraph(doc, "• Primary Patient (Standard User): Individuals managing chronic or temporary prescriptions. Characterized by regular mobile device usage; requires clean navigation, low-friction dose logging, and clear visual reminders.")
    add_styled_paragraph(doc, "• Elderly or Visually Impaired Patient: Users requiring high-contrast typography, large touch targets, color-coded status badges, and simplified one-tap 'TAKE' buttons on the primary dashboard.")
    add_styled_paragraph(doc, "• Family Member / Caregiver (Proposed User Class): Individuals designated to monitor adherence for a dependent family member. Requires multi-user family group associations and missed dose escalation alerts.")

    add_styled_heading(doc, "2.5 Operating Environment", level=2)
    add_styled_paragraph(doc,
        "The software operates across the following target hardware and software environments:"
    )
    add_styled_paragraph(doc, "• Client Operating System: Android 8.0 (API Level 26) through Android 15 (API Level 35); iOS 12.0 or higher; Modern Chromium/WebKit desktop browsers (Chrome, Edge, Safari, Firefox).")
    add_styled_paragraph(doc, "• Mobile Client Hardware: ARM64 or x86_64 processor, minimum 2 GB RAM, minimum 50 MB available internal storage, camera sensor (5.0 MP or higher with autofocus) for OCR scanning.")
    add_styled_paragraph(doc, "• Proposed Backend Server: PHP 8.1 or higher with PDO and OpenSSL extensions enabled; Apache 2.4 or Nginx web server; MySQL 8.0 or MariaDB 10.4 relational database engine.")

    add_styled_heading(doc, "2.6 Design and Implementation Constraints", level=2)
    add_styled_paragraph(doc, "• Cross-Platform Framework: All client components are implemented in Google Flutter (Dart SDK ^3.12.2) to maintain a unified cross-platform codebase.")
    add_styled_paragraph(doc, "• Battery Optimization Directives: On Android 12+ devices, exact alarm delivery requires explicit user granting of SCHEDULE_EXACT_ALARM permissions to prevent operating system process throttling.")
    add_styled_paragraph(doc, "• Storage Segregation: Because native mobile file systems restrict absolute path persistence across application reinstallations, medicine photos must be referenced using relative document paths and reconstructed dynamically at runtime.")
    add_styled_paragraph(doc, "• Web Storage Adaptation: For web deployment, file-system storage is bypassed in favor of sqflite_common_ffi_web and a dedicated binary BLOB table ('medicine_images') to preserve cross-platform parity.")

    add_styled_heading(doc, "2.7 Assumptions and Dependencies", level=2)
    add_styled_paragraph(doc, "• The host mobile operating system maintains an accurate system clock synchronized with network time protocols.")
    add_styled_paragraph(doc, "• The end user grants runtime permissions for notification posting and exact alarm execution when prompted.")
    add_styled_paragraph(doc, "• Images submitted for prescription and package scanning possess adequate focus, contrast, and resolution (minimum 720p) to allow reliable character extraction.")

    doc.add_page_break()

    # ---------------------------------------------------------
    # SECTION 3: SYSTEM FEATURES & FUNCTIONAL REQUIREMENTS
    # ---------------------------------------------------------
    add_styled_heading(doc, "3. System Features and Functional Requirements", level=1)
    add_styled_paragraph(doc,
        "This section provides detailed specifications for all twenty functional requirements of the Medicine Reminder App. Each requirement defines its operational purpose, preconditions, main execution sequence, expected result, failure behavior, priority, and objective acceptance criteria."
    )

    # FR-01 to FR-05 (Authentication & Account)
    add_requirement_box(doc,
        "FR-01", "User Account Registration",
        "Allow a new user to create a private account profile on the local mobile client.",
        "The application is installed and launched on the client device; the user is not currently authenticated.",
        "1. User navigates to the Registration Screen from the Login interface.\n2. User enters Full Name, Email Address, Password, and Password Confirmation.\n3. User taps the 'Register' button.\n4. Client validates email syntax and checks password length (min 6 characters) and equality.\n5. Provider serializes credentials into SharedPreferences under key 'user_<normalized_email>'.",
        "A confirmation message is displayed, and the client navigates the user back to the Login Screen.",
        "If the email is already registered, an exception ('User already registered') is raised and displayed in an error banner. If fields fail validation, red inline error hints are displayed.",
        "High",
        "User credentials must persist across app reboots; duplicate email registration must be rejected."
    )

    add_requirement_box(doc,
        "FR-02", "User Login and Session Persistence",
        "Authenticate existing users and establish an active application session.",
        "User profile exists in local SharedPreferences storage; application is on the Login Screen.",
        "1. User inputs registered Email Address and Password.\n2. User taps 'Login'.\n3. Client retrieves stored credentials string from SharedPreferences.\n4. Client validates password equality.\n5. Client records 'is_logged_in=true', 'current_user_email', and 'current_user_name' in preferences.\n6. Provider loads medicines and history, then transitions to MainShell.",
        "User is authenticated and redirected to the Home Screen dashboard.",
        "If email is not found, 'User not registered' is shown. If password mismatches, 'Incorrect password' is shown. UI remains on Login Screen.",
        "High",
        "Valid credentials allow access in < 500ms; app restarts must skip Login Screen if 'is_logged_in' is true."
    )

    add_requirement_box(doc,
        "FR-03", "User Logout and Session Invalidation",
        "Terminate the active user session and return client to unauthenticated state.",
        "User is currently logged in and viewing the Settings Screen.",
        "1. User navigates to Settings and taps the 'Logout' list item.\n2. Provider clears in-memory session fields (_currentUserEmail, _currentUserName, _isLoggedIn).\n3. Client removes 'current_user_email' and sets 'is_logged_in=false' in SharedPreferences.\n4. Client navigates to LoginScreen using Navigator.pushReplacement.",
        "The active session is cleared, and the Login Screen is displayed.",
        "If preference write fails, in-memory state is still cleared to prevent unauthorized dashboard access.",
        "Medium",
        "User session variables must be nullified; hardware back button must not return to dashboard."
    )

    add_requirement_box(doc,
        "FR-04", "Password Recovery (Proposed REST Integration)",
        "Allow users to request password reset credentials via server-side email dispatch.",
        "User is on the Forgot Password Screen; device has network access.",
        "1. User inputs registered email address and taps 'Send Reset Link'.\n2. Client displays an informative architecture dialogue detailing the planned REST endpoint 'POST /api/auth/forgot_password.php' and server mailer requirements.\n3. Upon cloud implementation, the server dispatches a time-limited reset token to the user's email.",
        "The user receives technical verification requirements; server dispatches reset token once connected.",
        "If email format is invalid, client displays validation hint. If server is unreachable, network failure dialogue is presented.",
        "Low (Proposed Feature)",
        "The client must not pretend to send emails when disconnected; it must display the exact API endpoint specification."
    )

    add_requirement_box(doc,
        "FR-05", "Social OAuth and Mobile OTP Authentication (Proposed REST Integration)",
        "Provide alternative sign-in avenues via Google, Facebook, X, and Mobile SMS OTP.",
        "User is on the Login Screen or Mobile Login Screen; network connectivity is active.",
        "1. User selects a third-party provider or inputs mobile phone number.\n2. Client presents an architectural integration modal specifying the required backend endpoint (e.g., POST /api/auth/google_login.php, POST /api/auth/mobile_send_otp.php).\n3. In mobile mode, a countdown timer (30s) and 6-digit OTP verification interface is previewed.",
        "User is informed of backend authorization prerequisites; interface enables testing of verification controls.",
        "Client enforces 10-digit mobile number validation and 6-digit OTP formatting before presenting endpoint specifications.",
        "Low (Proposed Feature)",
        "Clear technical dialogue displayed; no simulated fake authentication tokens generated."
    )

    # FR-06 to FR-12 (Medicine Management & Catalogue)
    add_requirement_box(doc,
        "FR-06", "Add Medicine Record (Single and Multi-Card)",
        "Create new medication schedules with customized dosage, timing, and optional visual attachments.",
        "User is authenticated and navigates to AddEditMedicineScreen.",
        "1. User enters Medicine Name (with catalogue auto-suggestions).\n2. User inputs Dosage (e.g., '1 Tablet', '500 mg') and selects Form Type.\n3. User chooses Frequency and sets reminder time slots.\n4. User sets course Start Date and End Date.\n5. Optionally, user attaches a photo or adds additional medicine form cards.\n6. User taps 'Save Medicine'.\n7. System validates inputs, copies photo to documents directory, inserts record into SQLite, and schedules OS alarms.",
        "Medicine records saved to SQLite 'medicines' table; exact alarms registered; Home dashboard updated.",
        "If required fields (name, dosage, times) are blank, invalid cards automatically expand and display validation alerts.",
        "High",
        "Record persisted in SQLite with valid UUID; exact alarm callbacks registered with system notification plugin."
    )

    add_requirement_box(doc,
        "FR-07", "Edit Existing Medicine Record",
        "Modify dosage, schedule intervals, instructions, or photos of an active medicine.",
        "Target medicine exists in SQLite database; user opens MedicineDetailsScreen and taps 'Edit'.",
        "1. AddEditMedicineScreen populates with the existing medicine attributes.\n2. User updates desired fields (e.g., updates frequency, modifies alarm times, changes photo).\n3. User taps 'Save Medicine'.\n4. System cancels existing notification alarms for the medicine ID.\n5. System updates SQLite 'medicines' table with updated attributes.\n6. If active, system schedules new exact alarms matching the updated times.",
        "Database updated; old notification slots purged and replaced with updated alarm intervals.",
        "If photo is marked for removal, previous image file is unlinked from storage disk. If validation fails, changes are rejected.",
        "High",
        "Database record matches edited values; old notification alarms are cancelled to prevent stale reminders."
    )

    add_requirement_box(doc,
        "FR-08", "View Medicine Details and Visual Information",
        "Display comprehensive information about a selected medicine.",
        "Medicine exists in database; user taps medicine card on Home or Medicines Screen.",
        "1. Client transitions to MedicineDetailsScreen.\n2. Screen displays medicine header with cached thumbnail image.\n3. Screen shows active/paused status switch, daily reminder time badges, course duration range, quantity remaining, instructions, and notes.\n4. Action bar provides direct access to Edit and Delete functions.",
        "Full medicine profile is displayed accurately within 200ms.",
        "If attached photo is missing or corrupted on disk, a generic medication form icon fallback is rendered.",
        "Medium",
        "All database fields displayed correctly; thumbnail renders without blocking main UI thread."
    )

    add_requirement_box(doc,
        "FR-09", "Delete Medicine Record with Cascade Purging",
        "Permanently delete a medicine along with all its alarms, logs, and stored photos.",
        "User opens MedicineDetailsScreen and selects the 'Delete' icon.",
        "1. System displays a confirmation dialogue warning that intake history and photos will be erased.\n2. User taps 'Delete' in dialogue.\n3. System cancels all 10 scheduled alarm slots for the medicine.\n4. System removes attached photo file from device storage.\n5. System executes SQLite DELETE on 'medicines' table (PRAGMA foreign_keys=ON triggers CASCADE delete on 'history' table).\n6. Provider refreshes state and pops view.",
        "Medicine, alarms, photo files, and historical intake records permanently purged.",
        "If deletion is cancelled, dialogue closes with no changes made.",
        "High",
        "Zero orphaned records remaining in SQLite 'history' table; all active alarms cancelled."
    )

    add_requirement_box(doc,
        "FR-10", "Toggle Medicine Active / Paused Status",
        "Temporarily pause medication reminders without deleting the record or history.",
        "Medicine exists in database; user toggles status switch in details screen.",
        "1. User flips the 'Active / Paused' switch in MedicineDetailsScreen.\n2. Repository updates 'isActive' flag in SQLite (0 or 1).\n3. If paused (0), repository invokes cancelNotification for all alarm slots.\n4. If resumed (1), repository reschedules notifications for all reminder times.\n5. Provider reloads data and updates badge indicators across screens.",
        "Switch reflects new status; alarm scheduler aligns with active state; intake generation ignores paused medications.",
        "If database update fails, switch reverts to its prior state with error notification.",
        "Medium",
        "Paused medicines must not trigger alarms or generate pending daily intake logs."
    )

    add_requirement_box(doc,
        "FR-11", "Real-Time Medicine Search and Status Filtering",
        "Filter and search active medicines by query string and operational status.",
        "User is viewing the Medicines Screen.",
        "1. User inputs text into the search bar.\n2. System performs case-insensitive substring matching against 'name' field.\n3. User taps filter chip ('All', 'Active', 'Inactive').\n4. List updates dynamically to display records satisfying both query and status filter.",
        "Medicines list updates smoothly in real time without screen flicker.",
        "If no medicines match criteria, a clear 'No matches found' placeholder is shown.",
        "Medium",
        "Search filter latency < 50ms across 100+ medicine records."
    )

    add_requirement_box(doc,
        "FR-12", "Pharmaceutical Recommendation Catalogue Autocomplete",
        "Provide clinical auto-suggestions of medication names, forms, and generic compositions.",
        "User is typing in the medicine name field in AddEditMedicineScreen.",
        "1. When user enters 2 or more characters, listener triggers MedicineRecommendationService.\n2. Service searches in-memory pharmaceutical catalogue (700+ entries) using prefix and substring matching.\n3. Floating suggestion cards appear below input field.\n4. User selects a suggestion; system auto-fills Name, Form Type dropdown, and Generic Name.",
        "Selected pharmaceutical name and standard form type auto-populate form fields.",
        "If user types a custom or uncatalogued drug name, suggestions hide automatically and user entry is preserved.",
        "Medium",
        "Suggestions render within 16ms of keystroke; selection accurately sets dropdown state."
    )

    # FR-13 to FR-15 (Alarms, Logging, History)
    add_requirement_box(doc,
        "FR-13", "Reminder Times Scheduling and Exact Alarms",
        "Schedule exact timezone-aware notifications for all medication dosage slots.",
        "Medicine is active; valid reminder times (HH:mm) are defined.",
        "1. Repository loops through reminderTimes list.\n2. Computes next occurrence of HH:mm; if time has passed today, rolls forward to tomorrow.\n3. Computes unique integer ID: (medicineId.hashCode + index) & 0x7FFFFFFF.\n4. Invokes FlutterLocalNotificationsPlugin.zonedSchedule with exactAllowWhileIdle and matchDateTimeComponents: DateTimeComponents.time.\n5. Receiver handles device reboot via ScheduledNotificationBootReceiver.",
        "Exact alarms registered in Android AlarmManager; notifications fire deterministically daily at scheduled time.",
        "If OS permission is denied, scheduling error is logged silently without blocking database write.",
        "High",
        "Notifications fire within 1 second of scheduled minute; survive device reboot."
    )

    add_requirement_box(doc,
        "FR-14", "Intake Logging and Status Lifecycle Transitions",
        "Record whether daily doses were taken, skipped, or missed, updating daily progress.",
        "Daily intake records generated in SQLite 'history' table for active medicines.",
        "1. Home Screen displays today's dose cards.\n2. User taps 'TAKE' -> Status updated to 'taken', actualTime set to DateTime.now().\n3. User taps 'SKIP' -> Status updated to 'skipped', actualTime set to DateTime.now().\n4. If scheduled time passes without action, provider auto-transitions status to 'missed'.\n5. Today's progress bar recalculates: (takenCount / totalCount * 100).",
        "Intake log updated in SQLite; progress ring animates smoothly; taken cards show strikethrough styling.",
        "User can tap status button to reset dose back to 'pending' if marked accidentally.",
        "High",
        "Status and timestamps persisted in SQLite; progress ring reflects taken/total ratio accurately."
    )

    add_requirement_box(doc,
        "FR-15", "Intake History Tracking and Multi-Criteria Filtering",
        "Review historical medication compliance with date range and medicine filters.",
        "User navigates to the History Screen.",
        "1. Provider loads all records from SQLite 'history' table ordered by date DESC, scheduledTime ASC.\n2. User can select Status Chip ('All', 'Taken', 'Skipped', 'Missed').\n3. User can filter by specific Medicine via dropdown.\n4. User can select a custom Date Range via date range picker.\n5. Screen renders filtered cards with formatted times and colored status indicators.",
        "Filtered list of past intake events displayed with compliance badges.",
        "If no records match filter criteria, empty state graphic and explanatory text are displayed.",
        "Medium",
        "Filtered records update instantly; date parsing handles leap years and timezone boundaries."
    )

    # FR-16 to FR-18 (Photos & Smart Scanner)
    add_requirement_box(doc,
        "FR-16", "Medicine Photo Capture and Storage",
        "Capture physical medicine photos via camera or gallery and store locally.",
        "User is in AddEditMedicineScreen and taps photo placeholder.",
        "1. Modal bottom sheet presents 'Take Photo', 'Choose from Gallery', and 'Remove Photo'.\n2. User selects Camera -> image_picker plugin opens hardware camera interface.\n3. User captures photo -> image bytes read and cached in memory.\n4. On form save, file written to App Documents directory with unique timestamped filename.\n5. Relative path saved in SQLite 'imagePath' column.",
        "Photo attached to medicine; thumbnail displayed in details and list views.",
        "On Web, image bytes are written to SQLite 'medicine_images' table BLOB. If permission denied, error snackbar is displayed.",
        "Medium",
        "Image stored without memory leaks; scaled to max 600x600 to prevent database bloat."
    )

    add_requirement_box(doc,
        "FR-17", "Smart Medicine Packaging Recognition (OCR)",
        "Extract brand name, strength, dosage form, and manufacturer from medicine packaging.",
        "User opens Smart Scanner in 'Package Mode' and captures a clear packaging photo.",
        "1. Scanner pre-processes image bytes.\n2. If backend OCR configured, sends to POST /api/scanner/extract-package.php; otherwise executes client regex and catalogue matching.\n3. Regex extracts strength (e.g. '650 mg') and form ('Tablet', 'Syrup').\n4. Fuzzy search matches brand against catalogue (e.g. 'Dolo 650' -> Paracetamol).\n5. ScannerReviewScreen displays detected fields and confidence rating (High/Medium/Low).\n6. User reviews and confirms -> data populates AddEditMedicineScreen.",
        "Recognized medicine name, strength, form, and image populated into medication creation form.",
        "If confidence is uncertain, user manually selects from alternative suggestion cards on the review screen.",
        "Medium",
        "Packaging OCR extracts strength and form accurately from clear images; provides alternative drug suggestions."
    )

    add_requirement_box(doc,
        "FR-18", "Smart Doctor's Prescription Parsing (OCR)",
        "Extract multiple medications, clinical frequencies, timings, and durations from prescriptions.",
        "User opens Smart Scanner in 'Prescription Mode' and captures doctor prescription.",
        "1. Client segments extracted text into individual medication lines (filtering headers/footers).\n2. Extracts clinical frequency abbreviations (OD=Once a day, BD=Twice a day, TDS=Three times, HS=Bedtime, SOS=As needed).\n3. Extracts food timing ('Before food', 'After food') and duration ('5 days').\n4. Lines with unverified fields explicitly flagged as 'Needs confirmation'.\n5. ScannerReviewScreen presents editable cards for each drug.\n6. User confirms -> multi-card form populated in AddEditMedicineScreen.",
        "Multiple prescription items converted into distinct medication creation cards simultaneously.",
        "Unclear clinical instructions default to 'Needs confirmation' requiring explicit user tap before saving.",
        "Medium",
        "Prescription parser strictly flags ambiguous handwriting; never invents clinical schedules."
    )

    # FR-19 to FR-20 (Themes, Settings & Family Sharing)
    add_requirement_box(doc,
        "FR-19", "Application Appearance and Theme Customization",
        "Toggle between custom warm Terracotta Light Theme and Dark Theme.",
        "User navigates to Settings Screen.",
        "1. User selects 'Light' or 'Dark' radio option in Appearance section.\n2. Provider updates _themeMode variable and writes 'theme_mode' to SharedPreferences.\n3. MaterialApp rebuilds with AppTheme.lightTheme (Warm Sand #F6F1E8) or AppTheme.darkTheme (Dark Surface #181513).\n4. User can also toggle reminder sound (Default, Gentle Chime, Urgent Bell, Digital Beep).",
        "Instant theme transition across all screens; preference preserved across restarts.",
        "If preference storage fails, in-memory theme remains active until next restart.",
        "Low",
        "Zero UI flickering during theme switch; all text contrast ratios maintain WCAG AA compliance."
    )

    add_requirement_box(doc,
        "FR-20", "Family Sharing and Caregiver Synchronization (Proposed Design)",
        "Allow caregivers to monitor medication adherence and receive missed dose alerts.",
        "Patient and caregiver have registered accounts; cloud backend is active.",
        "1. Patient creates Family Group in app; server generates 6-digit invite code.\n2. Caregiver enters invite code; server links caregiver to patient profile.\n3. Patient's local dose intake logs sync to cloud MySQL database.\n4. If patient fails to log dose within 30 minutes of scheduled alarm, cloud dispatches push notification to caregiver device.\n5. Caregiver views shared adherence timeline.",
        "Caregiver receives timely notifications of missed doses; shared compliance transparency established.",
        "If patient revokes caregiver permissions, sync and notifications terminate immediately.",
        "Low (Proposed Architecture)",
        "Complete REST endpoints, MySQL tables, and protocol documented for server implementation."
    )

    doc.add_page_break()

    # ---------------------------------------------------------
    # SECTION 4: EXTERNAL INTERFACE REQUIREMENTS
    # ---------------------------------------------------------
    add_styled_heading(doc, "4. External Interface Requirements", level=1)

    add_styled_heading(doc, "4.1 User Interfaces", level=2)
    add_styled_paragraph(doc,
        "The Medicine Reminder App UI is built upon Google's Material 3 design system, customized with a distinctive, warm medical aesthetic. The visual hierarchy utilizes curated color tokens:"
    )
    add_styled_paragraph(doc, "• Primary Brand Token: Terracotta (#B85C38 in Light Mode, #D47A55 in Dark Mode) conveying warmth, care, and approachability rather than sterile clinical blues.")
    add_styled_paragraph(doc, "• Background & Surfaces: Warm Sand (#F6F1E8) background with Cream (#FFFDFC) card surfaces in Light Mode; Deep Charcoal (#181513) with Elevated Surface (#24201D) in Dark Mode.")
    add_styled_paragraph(doc, "• Status Color Tokens: Muted Gold (#B7A45B) for Taken/Success, Warm Amber (#E7A83E) for Upcoming/Accent, and Crimson (#B94A48) for Error/Missed.")
    add_styled_paragraph(doc, "• Navigation Shell: MainShell implements a bottom NavigationBar with four primary destinations: Home (Dashboard), Medicines (Catalogue), History (Compliance Log), and Settings (Preferences). ResponsiveContainer enforces comfortable horizontal bounds on tablets and foldables.")

    add_styled_heading(doc, "4.2 Hardware Interfaces", level=2)
    add_styled_paragraph(doc,
        "The application interfaces directly with host device hardware components:"
    )
    add_styled_paragraph(doc, "• Camera Hardware: Interfaced via camera / image_picker plugins to capture packaging and prescription documents. Requires auto-focus capability and minimum 5.0 megapixel resolution.")
    add_styled_paragraph(doc, "• Audio & Haptic Transducers: Utilized by the notification manager to sound audible alerts and initiate vibration patterns when alarms trigger.")
    add_styled_paragraph(doc, "• Real-Time Clock (RTC): Host hardware crystal oscillator provides exact timestamp interrupts required for the operating system AlarmManager to wake the device.")

    add_styled_heading(doc, "4.3 Software Interfaces", level=2)
    add_styled_paragraph(doc, "• Flutter Engine (v3.12+): Renders widget trees via the Impeller/Skia graphics pipelines at a target 60 frames per second.")
    add_styled_paragraph(doc, "• SQLite Engine (sqflite v2.3.3): Embedded C-library relational database providing ACID transactions on Android and iOS.")
    add_styled_paragraph(doc, "• Local Notifications Plugin (v17.2.1): Platform-channel bridge to Android NotificationManager and iOS UNUserNotificationCenter.")
    add_styled_paragraph(doc, "• Path Provider (v2.1.2): Resolves platform-specific sandboxed directories (getApplicationDocumentsDirectory).")

    add_styled_heading(doc, "4.4 Communication Interfaces", level=2)
    add_styled_paragraph(doc,
        "For planned backend communication, the client utilizes standard RESTful protocols:"
    )
    add_styled_paragraph(doc, "• Transport Protocol: HTTPS over TLS 1.3 to guarantee encrypted transmission of medical payloads.")
    add_styled_paragraph(doc, "• Payload Format: UTF-8 encoded JSON with standard response envelopes (success, data, error, code).")
    add_styled_paragraph(doc, "• Authorization: HTTP Authorization header using standard Bearer Token formatting (Authorization: Bearer <token>).")

    add_styled_heading(doc, "4.5 Mobile Device Permissions", level=2)
    perm_headers = ["Android Permission Identifier", "Protection Level", "Purpose & Justification in Application"]
    perm_rows = [
        ["POST_NOTIFICATIONS", "Dangerous (Runtime)", "Required on Android 13+ (API 33+) to display visual reminders and dose alerts."],
        ["SCHEDULE_EXACT_ALARM", "Normal / Special", "Required on Android 12+ (API 31+) to schedule deterministic medication alarm intents."],
        ["RECEIVE_BOOT_COMPLETED", "Normal", "Allows ScheduledNotificationBootReceiver to reschedule all active alarms on device reboot."],
        ["CAMERA", "Dangerous (Runtime)", "Allows user to photograph physical medicine packaging and prescriptions for OCR."],
        ["READ_MEDIA_IMAGES", "Dangerous (Runtime)", "Required on Android 13+ to select existing prescription images from gallery storage."],
    ]
    create_table(doc, perm_headers, perm_rows, [2.0, 1.4, 2.87])

    doc.add_page_break()

    # ---------------------------------------------------------
    # SECTION 5: NON-FUNCTIONAL REQUIREMENTS
    # ---------------------------------------------------------
    add_styled_heading(doc, "5. Non-Functional Requirements", level=1)
    add_styled_paragraph(doc,
        "Non-functional requirements define the quality attributes, performance benchmarks, security guarantees, and operational limits of the Medicine Reminder App."
    )

    nfr_data = [
        ("NFR-01", "Performance Latency Benchmarks", 
         "Local database read/write queries must execute in < 100 milliseconds for standard operations. Cold launch to interactive dashboard must complete in < 2.0 seconds on mid-range Android devices (Snapdragon 680 or equivalent). UI rendering must maintain a consistent 60 FPS without jank during list scrolling."),
        ("NFR-02", "Reliability and Alarm Survivability",
         "The alarm scheduling system must maintain a Mean Time Between Failures (MTBF) exceeding 720 operating hours. All active medication alarms must survive operating system restarts and battery optimization cycles via the ScheduledNotificationBootReceiver."),
        ("NFR-03", "Security and Data Sandboxing",
         "All medication profiles, logs, and photos must be restricted to application-private sandboxed directories on Android and iOS. User passwords stored in local SharedPreferences must be hashed using SHA-256 with cryptographic salt in production."),
        ("NFR-04", "Usability and Accessibility",
         "The user interface must achieve a minimum contrast ratio of 4.5:1 for body text compliant with WCAG 2.1 Level AA. Interactive buttons must have a minimum touch target size of 48x48 dp. All primary workflow tasks must be achievable in <= 3 taps from the home dashboard."),
        ("NFR-05", "Maintainability and Modularity",
         "The Dart codebase must strictly adhere to the layered repository pattern. Separation of concerns must isolate presentation widgets from business logic (ChangeNotifierProvider) and data persistence (SQLite StorageService)."),
        ("NFR-06", "Platform Compatibility",
         "The mobile application must provide uniform functionality across Android 8.0 (API 26) through Android 15 (API 35) and iOS 12.0+. Responsive container widgets must dynamically adapt layouts across screen widths from 360dp (compact phones) to 840dp+ (tablets)."),
        ("NFR-07", "Scalability and Storage Capacity",
         "The embedded SQLite schema must support at least 500 active medicine records and 50,000 historical intake log entries without query execution degradation exceeding 150ms. Database indexes must be enforced on 'medicineId' and 'date' columns."),
        ("NFR-08", "Data Integrity and ACID Compliance",
         "Relational integrity must be maintained using SQLite Foreign Keys with ON DELETE CASCADE constraints. Multi-card medicine creation and bulk imports must execute within atomic database transactions with rollback capability on failure."),
        ("NFR-09", "Offline Autonomy and Availability",
         "Core reminder scheduling, dosage tracking, intake logging, and pharmaceutical catalogue auto-complete must operate with 100% availability in complete airplane/offline mode. Planned cloud services target 99.5% operational uptime."),
    ]
    nfr_table = doc.add_table(rows=len(nfr_data) + 1, cols=3)
    set_table_borders(nfr_table)
    nfr_headers = ["NFR ID", "Quality Dimension", "Measurable Specification & Verification Criteria"]
    for i, h in enumerate(nfr_headers):
        cell = nfr_table.rows[0].cells[i]
        cell.text = h
        set_cell_background(cell, "E8EEF5")
        set_cell_margins(cell, top=100, bottom=100, left=100, right=100)
        p = cell.paragraphs[0]
        p.runs[0].font.name = "Calibri"
        p.runs[0].font.size = Pt(9.5)
        p.runs[0].font.bold = True
        p.runs[0].font.color.rgb = RGBColor(20, 45, 80)
    for idx, (nid, dim, spec) in enumerate(nfr_data):
        row = nfr_table.rows[idx + 1]
        c0, c1, c2 = row.cells[0], row.cells[1], row.cells[2]
        c0.width = Inches(0.9)
        c1.width = Inches(1.8)
        c2.width = Inches(3.57)
        c0.text = nid
        c1.text = dim
        c2.text = spec
        bg = "FFFFFF" if idx % 2 == 0 else "F9FBFC"
        set_cell_background(c0, bg)
        set_cell_background(c1, bg)
        set_cell_background(c2, bg)
        set_cell_margins(c0, top=70, bottom=70, left=100, right=100)
        set_cell_margins(c1, top=70, bottom=70, left=100, right=100)
        set_cell_margins(c2, top=70, bottom=70, left=100, right=100)
        c0.paragraphs[0].runs[0].font.name = "Calibri"
        c0.paragraphs[0].runs[0].font.size = Pt(9.0)
        c0.paragraphs[0].runs[0].font.bold = True
        c0.paragraphs[0].runs[0].font.color.rgb = RGBColor(31, 73, 125)
        c1.paragraphs[0].runs[0].font.name = "Calibri"
        c1.paragraphs[0].runs[0].font.size = Pt(9.0)
        c1.paragraphs[0].runs[0].font.bold = True
        c2.paragraphs[0].paragraph_format.line_spacing = 1.15
        c2.paragraphs[0].runs[0].font.name = "Calibri"
        c2.paragraphs[0].runs[0].font.size = Pt(9.0)

    doc.add_page_break()

    # ---------------------------------------------------------
    # SECTION 6: USE CASES & INTERACTION DIAGRAMS
    # ---------------------------------------------------------
    add_styled_heading(doc, "6. Use Cases", level=1)
    add_styled_paragraph(doc,
        "This section documents the formal use cases governing user interactions with the Medicine Reminder App, mapped to their corresponding Functional Requirements."
    )

    add_diagram_figure(doc, "fig03_use_case.png", "3", "Use Case Diagram",
        "Overview of system use cases showing relationships between Patient, System Clock Timer, and Proposed Caregiver actors.",
        width_inches=5.8
    )

    uc_summary = [
        ("UC-01", "User Login and Session Initialization", "Primary Patient", "App launched; account exists", "Patient logs in; preferences loaded; dashboard displayed.", "FR-02"),
        ("UC-02", "Register New User Account", "Primary Patient", "App launched; unauthenticated", "New user registered in local preferences.", "FR-01"),
        ("UC-03", "Add New Medicine Record", "Primary Patient", "Authenticated; on Home/Meds view", "Medicine saved to SQLite; alarms scheduled.", "FR-06, FR-12, FR-13"),
        ("UC-04", "Edit Medicine Details", "Primary Patient", "Medicine exists in database", "Medicine attributes updated; alarms rescheduled.", "FR-07, FR-13"),
        ("UC-05", "Delete Medicine Record", "Primary Patient", "Medicine exists in database", "Medicine, history, alarms, and photos purged.", "FR-09"),
        ("UC-06", "Receive Scheduled Reminder Alert", "System Clock", "Alarm timestamp reached by OS", "Banner alert displayed with sound & vibration.", "FR-13"),
        ("UC-07", "Log Medication Intake (Taken/Skipped)", "Primary Patient", "Pending dose available today", "Status logged in SQLite; progress ring increments.", "FR-14"),
        ("UC-08", "Filter and Review Adherence History", "Primary Patient", "History records exist in SQLite", "Filtered history timeline rendered on screen.", "FR-15"),
        ("UC-09", "Scan Medicine Packaging (OCR)", "Primary Patient", "Camera permission granted", "Packaging text extracted; form pre-filled.", "FR-16, FR-17"),
        ("UC-10", "Scan Doctor Prescription (Multi-Drug)", "Primary Patient", "Camera permission granted", "Prescription items extracted; multi-cards filled.", "FR-16, FR-18"),
        ("UC-11", "Toggle Theme and Sound Preferences", "Primary Patient", "On Settings Screen", "Theme toggled; preference saved in storage.", "FR-19"),
        ("UC-12", "Family Sharing & Caregiver Sync", "Caregiver / Patient", "Cloud backend active (Proposed)", "Caregiver linked; missed dose alerts dispatched.", "FR-20"),
    ]
    create_table(doc, ["Use Case ID", "Use Case Title", "Primary Actor", "Preconditions", "Postconditions / Outcome", "Mapped FR IDs"], uc_summary, [0.7, 1.3, 0.9, 1.1, 1.57, 0.7])

    add_styled_heading(doc, "6.1 Detailed Interaction and Activity Flows", level=2)
    add_styled_paragraph(doc,
        "The following diagrams visualize the detailed activity logic and sequence execution flows for critical operations."
    )

    add_diagram_figure(doc, "fig04_activity_login.png", "4", "Activity Diagram for User Login",
        "Workflow diagram representing splash screen auth verification, credential validation, error feedback, and session establishment.",
        width_inches=5.2
    )

    add_diagram_figure(doc, "fig05_activity_add_medicine.png", "5", "Activity Diagram for Adding a Medicine",
        "Complete activity flow covering form input, drug catalogue auto-complete, photo capture, SQLite insertion, and exact alarm registration.",
        width_inches=5.2
    )

    add_diagram_figure(doc, "fig06_activity_reminder.png", "6", "Activity Diagram for Setting and Receiving a Medicine Reminder",
        "Activity lifecycle of a scheduled notification from exact alarm registration, device trigger, user 'TAKE'/'SKIP' actions, to auto-missed transitions.",
        width_inches=5.2
    )

    add_diagram_figure(doc, "fig07_activity_scanner.png", "7", "Activity Diagram for Scanning a Medicine or Prescription",
        "Operational flow of the Smart Scanner showing packaging vs prescription branches, OCR extraction, confidence scoring, review screen, and form population.",
        width_inches=5.2
    )

    add_diagram_figure(doc, "fig08_activity_family.png", "8", "Activity Diagram for Family Sharing (Proposed Design)",
        "Proposed workflow illustrating family invite code generation, caregiver linking, adherence synchronization, and missed dose escalation push alerts.",
        width_inches=5.2
    )

    add_diagram_figure(doc, "fig13_seq_add_medicine.png", "13", "Sequence Diagram for Adding a Medicine",
        "Message sequence showing interactions between Patient, AddEditMedicineScreen, MedicineProvider, MedicineRepository, SQLite StorageService, and NotificationService.",
        width_inches=5.8
    )

    add_diagram_figure(doc, "fig14_seq_reminder.png", "14", "Sequence Diagram for Medicine Reminder Notification",
        "Sequence of message exchanges during exact alarm trigger, notification delivery, user tap on 'TAKE', and reactive dashboard state recalculation.",
        width_inches=5.8
    )

    add_diagram_figure(doc, "fig15_seq_auth.png", "15", "Sequence Diagram for Authentication",
        "Message trace illustrating credential retrieval from SharedPreferences, password validation, session key assignment, and navigation routing.",
        width_inches=5.8
    )

    add_diagram_figure(doc, "fig16_state_lifecycle.png", "16", "State Diagram for Medicine and Reminder Lifecycle",
        "State machine diagram modeling medication states (Draft, Active, Paused, Deleted) and daily intake states (Pending, Taken, Skipped, Missed).",
        width_inches=5.5
    )

    doc.add_page_break()

    # ---------------------------------------------------------
    # SECTION 7: DATA REQUIREMENTS & DATA FLOWS
    # ---------------------------------------------------------
    add_styled_heading(doc, "7. Data Requirements", level=1)
    add_styled_paragraph(doc,
        "Data requirements encompass the local client database schema (SQLite), SharedPreferences key-value configurations, and the proposed cloud database schema (MySQL) designed for future server-side synchronization."
    )

    add_diagram_figure(doc, "fig09_dfd_lvl0.png", "9", "Data Flow Diagram (DFD) Level 0",
        "Context-level data flow diagram showing data streams between external entities (User, Camera, Clock, Cloud API) and the central system process.",
        width_inches=5.8
    )

    add_diagram_figure(doc, "fig10_dfd_lvl1.png", "10", "Data Flow Diagram (DFD) Level 1",
        "Decomposed data flow diagram showing primary system processes (Auth, Meds, Reminders, Intake History, Scanner, Preferences) and local data stores.",
        width_inches=5.8
    )

    add_diagram_figure(doc, "fig11_erd.png", "11", "Entity-Relationship Diagram (ERD)",
        "Relational model illustrating entities (USERS, MEDICINES, MEDICINE_INTAKES, MEDICINE_IMAGES, SCANNED_PRESCRIPTIONS) and cardinality constraints.",
        width_inches=5.2
    )

    add_styled_heading(doc, "7.1 Local SQLite Database Schema (medicine_reminder.db)", level=2)
    add_styled_paragraph(doc,
        "The application maintains an embedded SQLite database (Version 3) initialized via StorageService. SQLite foreign key enforcement is activated via 'PRAGMA foreign_keys = ON' to ensure cascade integrity."
    )

    add_styled_paragraph(doc, "Table 7.1: SQLite Table 'medicines'", bold_prefix="Schema Definition: ")
    med_cols = [
        ["id", "TEXT", "PRIMARY KEY", "Unique UUID identifying medicine (e.g. 550e8400-e29b...)"],
        ["name", "TEXT", "NOT NULL", "Commercial brand or trade name of medication."],
        ["dosage", "TEXT", "NOT NULL", "Dosage specification (e.g. '1 Tablet', '650 mg', '5 ml')."],
        ["type", "TEXT", "NOT NULL", "Physical dosage form: Tablet, Capsule, Syrup, Injection, Drops, Other."],
        ["frequency", "TEXT", "NOT NULL", "Frequency interval: Once a day, Twice a day, Three times, Custom."],
        ["reminderTimes", "TEXT", "NOT NULL", "Comma-separated 24-hour time strings (e.g. '08:00,20:00')."],
        ["startDate", "TEXT", "NOT NULL", "ISO8601 string representing course start date (e.g. '2026-10-12T00:00:00.000')."],
        ["endDate", "TEXT", "NOT NULL", "ISO8601 string representing course end date."],
        ["notes", "TEXT", "NULLABLE", "Optional user remarks, doctor advice, or prescription notes."],
        ["instructions", "TEXT", "NULLABLE", "Food relationship instructions: 'Before food', 'After food', 'With water'."],
        ["quantity", "INTEGER", "NULLABLE", "Total stock or pills remaining in packaging."],
        ["isActive", "INTEGER", "DEFAULT 1", "Active status boolean: 1 for active/scheduled, 0 for paused."],
        ["imagePath", "TEXT", "NULLABLE", "Relative path to photo in app documents directory (e.g. 'med_photo_uuid_ts.jpg')."],
        ["createdAt", "TEXT", "NOT NULL", "ISO8601 creation timestamp."],
    ]
    create_table(doc, ["Column Name", "SQLite Data Type", "Constraints", "Description & Usage"], med_cols, [1.3, 1.1, 1.1, 2.77])

    add_styled_paragraph(doc, "Table 7.2: SQLite Table 'history'", bold_prefix="Schema Definition: ")
    hist_cols = [
        ["id", "TEXT", "PRIMARY KEY", "Composite ID: '<medId>_<dateStr>_<timeStr>' guaranteeing uniqueness."],
        ["medicineId", "TEXT", "NOT NULL, FK", "Foreign key referencing medicines(id) ON DELETE CASCADE."],
        ["medicineName", "TEXT", "NOT NULL", "Denormalized medicine name for fast reporting."],
        ["dosage", "TEXT", "NOT NULL", "Denormalized dosage string."],
        ["scheduledTime", "TEXT", "NOT NULL", "Scheduled time slot string formatted as 'HH:mm'."],
        ["actualTime", "TEXT", "NULLABLE", "ISO8601 timestamp recording when user marked dose taken or skipped."],
        ["status", "TEXT", "NOT NULL", "Intake status enum: 'pending', 'taken', 'skipped', 'missed'."],
        ["date", "TEXT", "NOT NULL", "Scheduled date string formatted as 'yyyy-MM-dd'."],
    ]
    create_table(doc, ["Column Name", "SQLite Data Type", "Constraints", "Description & Usage"], hist_cols, [1.3, 1.1, 1.1, 2.77])

    add_styled_paragraph(doc, "Table 7.3: SQLite Table 'medicine_images' (Web / Memory Fallback)", bold_prefix="Schema Definition: ")
    img_cols = [
        ["id", "TEXT", "PRIMARY KEY", "Image filename identifier (e.g. 'med_photo_uuid_ts.jpg')."],
        ["bytes", "BLOB", "NOT NULL", "Raw binary bytes of the compressed medication image."],
    ]
    create_table(doc, ["Column Name", "SQLite Data Type", "Constraints", "Description & Usage"], img_cols, [1.5, 1.2, 1.2, 2.37])

    add_styled_heading(doc, "7.2 SharedPreferences Key-Value Storage", level=2)
    sp_headers = ["Key Name", "Data Type", "Default Value", "Purpose in System"]
    sp_rows = [
        ["is_logged_in", "bool", "false", "Session flag indicating whether user is authenticated."],
        ["current_user_email", "String", "null", "Email address of currently authenticated user session."],
        ["current_user_name", "String", "null", "Display name of authenticated user."],
        ["user_<email>", "String", "null", "Registered account record serialized as 'Name:Password'."],
        ["theme_mode", "String", "'light'", "Active theme setting: 'light' or 'dark'."],
        ["notifications_enabled", "bool", "true", "Global master toggle for medication notification alerts."],
        ["reminder_sound", "String", "'Default'", "Selected alarm sound preference: Default, Gentle, Urgent, Beep."],
        ["php_scanner_api_url", "String", "'http://localhost/api'", "Configured REST API endpoint URL for remote OCR."],
    ]
    create_table(doc, sp_headers, sp_rows, [1.6, 0.9, 1.1, 2.67])

    add_styled_heading(doc, "7.3 Proposed MySQL Cloud Database Schema (medicine_reminder_db)", level=2)
    add_styled_paragraph(doc,
        "The planned multi-tenant cloud database (backend/database/schema.sql) specifies four core relational tables with foreign keys and character collation utf8mb4_unicode_ci:"
    )
    add_styled_paragraph(doc, "• Table 'users': Columns id (VARCHAR 36 PK), name (VARCHAR 100), email (VARCHAR 191 UNIQUE), password_hash (VARCHAR 255), phone (VARCHAR 20), created_at, updated_at.")
    add_styled_paragraph(doc, "• Table 'medicines': Columns id (VARCHAR 36 PK), user_id (VARCHAR 36 FK), name, generic_name, dosage, type, frequency, reminder_times, start_date, end_date, notes, instructions, quantity, is_active, image_path, created_at.")
    add_styled_paragraph(doc, "• Table 'medicine_intakes': Columns id (VARCHAR 64 PK), medicine_id (VARCHAR 36 FK), scheduled_time, actual_time, status (ENUM taken/skipped/missed/pending), date, created_at.")
    add_styled_paragraph(doc, "• Table 'scanned_prescriptions': Audit table tracking OCR uploads with columns id, user_id (FK), scan_type (ENUM package/prescription), raw_ocr_text, detected_medicines_count, created_at.")

    doc.add_page_break()

    # ---------------------------------------------------------
    # SECTION 8: SYSTEM ARCHITECTURE
    # ---------------------------------------------------------
    add_styled_heading(doc, "8. System Architecture", level=1)
    add_styled_paragraph(doc,
        "The Medicine Reminder App follows a clean four-tier cross-platform architecture that cleanly separates Presentation, State Management, Repositories, Core Services, and Storage engines."
    )

    add_diagram_figure(doc, "fig12_class.png", "12", "Class Diagram",
        "Object-oriented class diagram illustrating domain models (Medicine, MedicineIntake), repository, services, provider, and their associations.",
        width_inches=5.8
    )

    add_diagram_figure(doc, "fig17_component.png", "17", "Component Diagram",
        "Component architecture diagram displaying relationships between client Flutter modules, state engines, local storage plugins, and planned backend API components.",
        width_inches=5.8
    )

    add_diagram_figure(doc, "fig18_deployment.png", "18", "Deployment Diagram",
        "Physical deployment topology modeling the client device hardware/OS execution environment and the proposed production web server / database node.",
        width_inches=5.8
    )

    add_diagram_figure(doc, "fig19_navigation.png", "19", "Navigation Flow Diagram",
        "Screen routing hierarchy illustrating transitions from splash check through authentication, main shell tabs, forms, and scanner modals.",
        width_inches=5.8
    )

    add_styled_heading(doc, "8.1 Architectural Layers Breakdown", level=2)
    add_styled_paragraph(doc, "1. Presentation Layer: Built with Flutter stateless and stateful widgets adhering to Material 3 guidelines. Screens (HomeScreen, MedicinesScreen, HistoryScreen, SettingsScreen, AddEditMedicineScreen, SmartScannerScreen) consume providers via Provider.of and Consumer widgets without directly invoking database code.")
    add_styled_paragraph(doc, "2. State Management Layer: Implemented using Provider (ChangeNotifierProvider) with MedicineProvider acting as the central state controller. It orchestrates user sessions, caches thumbnail images in-memory (_imageCache), calculates todayProgress percentages, and computes nextUpcomingReminder.")
    add_styled_paragraph(doc, "3. Repository Layer: MedicineRepository acts as an abstraction mediator between the provider, local SQLite database, and OS notification scheduler. It encapsulates cross-cutting concerns, such as ensuring that updating a medicine automatically cancels and reschedules notification slots.")
    add_styled_paragraph(doc, "4. Service Layer: Contains four focused domain services: StorageService (SQLite database transactions and image file operations), NotificationService (exact alarms, timezone conversions, and boot receiver registration), ScannerService (OCR pattern parsing and confidence scoring), and MedicineRecommendationService (in-memory pharmaceutical catalogue).")
    add_styled_paragraph(doc, "5. Proposed Backend Layer: Implemented in PHP 8.1 with PDO. Provides bulk transaction creation (bulk-create.php), server-side OCR processing with file size validation (extract-package.php, extract-prescription.php), and Bearer token verification.")

    doc.add_page_break()

    # ---------------------------------------------------------
    # SECTION 9: BUSINESS RULES & CONSTRAINTS
    # ---------------------------------------------------------
    add_styled_heading(doc, "9. Business Rules and Constraints", level=1)
    br_data = [
        ("BR-01", "Mandatory Medication Identification", "Every medication entered into the system must possess a non-empty Name and non-empty Dosage. Records lacking these attributes cannot be saved."),
        ("BR-02", "Course Chronology Integrity", "The course End Date must be greater than or equal to the Start Date. If a user advances the Start Date past the End Date, the End Date must automatically increment."),
        ("BR-03", "Reminder Interval Requirement", "An active medicine must define at least one valid reminder time formatted in 24-hour 'HH:mm'. If custom frequency is chosen, the time list must not be empty."),
        ("BR-04", "Cascade Deletion Rule", "Permanently deleting a medicine must automatically cancel all scheduled notification alarms, delete associated image files from disk, and delete all matching intake history logs."),
        ("BR-05", "Automatic Missed Status Transition", "When daily intake logs are evaluated, any pending dose whose scheduled time has elapsed without user acknowledgement is automatically transitioned to 'missed' status."),
        ("BR-06", "Offline Autonomy Directive", "All core application functions—including medication profile management, alarm notifications, intake logging, and catalogue search—must operate without internet connectivity."),
        ("BR-07", "Prescription OCR Non-Invention Policy", "The scanner engine must never invent or guess clinical schedules when uncertain; ambiguous prescription lines must be explicitly flagged as 'Needs confirmation' requiring user validation."),
    ]
    create_table(doc, ["Rule ID", "Business Rule Title", "Rule Description & Compliance Constraint"], br_data, [1.0, 1.8, 3.47])

    # ---------------------------------------------------------
    # SECTION 10: ERROR HANDLING & EXCEPTIONS
    # ---------------------------------------------------------
    add_styled_heading(doc, "10. Error Handling and Exceptional Conditions", level=1)
    err_data = [
        ("Database Lock / Migration Error", "If SQLite database opening fails or version upgrade encounters schema collisions, operations are wrapped in try-catch blocks with defensive ALTER TABLE fallback logic to prevent app crashes."),
        ("Notification Permission Denied", "If user denies POST_NOTIFICATIONS or SCHEDULE_EXACT_ALARM permissions, NotificationService logs the exception silently, allowing database records to be saved safely without crashing the client."),
        ("Camera Hardware Unavailable", "If device camera hardware is absent, broken, or permission is revoked, SmartScannerScreen catches the platform exception and displays a prominent error banner directing user to pick from Gallery."),
        ("Unreadable / Low-Light OCR Scan", "When an image contains illegible text or no identifiable drug keywords, ScannerService returns MatchConfidence.uncertain with empty lists, prompting the user to edit fields or retake the photo."),
        ("Image File Missing on Disk", "If an image path stored in SQLite points to a deleted or inaccessible file, StorageService catches the error and AppImageWidget gracefully renders a generic medication form icon."),
        ("Backend Server Unreachable", "When querying the planned PHP OCR API, if connection times out or returns HTTP 500, ScannerService falls back immediately to client-side catalogue parsing with zero data loss."),
    ]
    create_table(doc, ["Exceptional Condition", "Mitigation Strategy & System Behavior"], err_data, [2.0, 4.27])

    # ---------------------------------------------------------
    # SECTION 11: SECURITY, PRIVACY & BACKUP
    # ---------------------------------------------------------
    add_styled_heading(doc, "11. Security, Privacy, and Backup Considerations", level=1)
    add_styled_paragraph(doc,
        "1. Sandboxed Local Storage: SQLite database files and medicine photos reside within the application's private sandboxed internal directory (/data/user/0/<package>/app_flutter on Android), preventing access by other installed applications."
    )
    add_styled_paragraph(doc,
        "2. Medical Privacy Preservation: The application functions without third-party analytics, ad trackers, or unauthorized data exfiltration. Prescription photos remain on the local device unless explicitly uploaded to a user-configured server."
    )
    add_styled_paragraph(doc,
        "3. Local Credential Storage: Account passwords in the current prototype are stored in SharedPreferences. For production deployment, integration with flutter_secure_storage utilizing Android Keystore and iOS Keychain is specified."
    )
    add_styled_paragraph(doc,
        "4. Server-Side OCR API Key Isolation: Server-side vision API keys (e.g., Google Cloud Vision, AWS Rekognition) are stored in server environment variables (OCR_SERVICE_API_KEY) and never embedded within the client binary."
    )
    add_styled_paragraph(doc,
        "5. Backup and Reset Operations: The Settings screen provides a dedicated Danger Zone with clear destructive confirmation dialogues for 'Clear History' (wiping intake logs while preserving medicines) and 'Clear All Data' (factory reset)."
    )

    doc.add_page_break()

    # ---------------------------------------------------------
    # SECTION 12: REQUIREMENTS TRACEABILITY MATRIX (RTM)
    # ---------------------------------------------------------
    add_styled_heading(doc, "12. Requirements Traceability Matrix", level=1)
    add_styled_paragraph(doc,
        "The Requirements Traceability Matrix (RTM) links each functional requirement to its corresponding Use Case, primary Dart/Flutter source files, and formal verification Test Cases."
    )

    add_diagram_figure(doc, "fig20_traceability.png", "20", "Requirements Traceability Diagram",
        "End-to-end traceability diagram mapping high-level business goals to functional requirements, implementation modules, and test suites.",
        width_inches=5.8
    )

    rtm_data = [
        ("FR-01", "Registration", "UC-02", "lib/screens/auth/register_screen.dart, lib/providers/medicine_provider.dart", "TC-01"),
        ("FR-02", "Login", "UC-01", "lib/screens/auth/login_screen.dart, lib/providers/medicine_provider.dart", "TC-02"),
        ("FR-03", "Logout", "UC-01", "lib/screens/settings/settings_screen.dart, lib/providers/medicine_provider.dart", "TC-03"),
        ("FR-04", "Password Reset", "UC-01", "lib/screens/auth/forgot_password_screen.dart", "TC-02"),
        ("FR-05", "Social / Mobile", "UC-01", "lib/screens/auth/login_screen.dart, mobile_login_screen.dart", "TC-02"),
        ("FR-06", "Add Medicine", "UC-03", "lib/screens/medicines/add_edit_medicine_screen.dart, lib/models/medicine.dart", "TC-04"),
        ("FR-07", "Edit Medicine", "UC-04", "lib/screens/medicines/add_edit_medicine_screen.dart, medicine_repository.dart", "TC-05"),
        ("FR-08", "View Details", "UC-04", "lib/screens/medicines/medicine_details_screen.dart", "TC-06"),
        ("FR-09", "Delete Medicine", "UC-05", "lib/screens/medicines/medicine_details_screen.dart, storage_service.dart", "TC-07"),
        ("FR-10", "Toggle Status", "UC-04", "lib/screens/medicines/medicine_details_screen.dart, medicine_repository.dart", "TC-06"),
        ("FR-11", "Search & Filter", "UC-03", "lib/screens/medicines/medicines_screen.dart", "TC-05"),
        ("FR-12", "Drug Catalogue", "UC-03", "lib/services/medicine_recommendation_service.dart", "TC-14"),
        ("FR-13", "Reminder Alarms", "UC-06", "lib/services/notification_service.dart, AndroidManifest.xml", "TC-08"),
        ("FR-14", "Intake Logging", "UC-07", "lib/screens/home/home_screen.dart, lib/models/medicine_intake.dart", "TC-09"),
        ("FR-15", "History Review", "UC-08", "lib/screens/history/history_screen.dart, storage_service.dart", "TC-11"),
        ("FR-16", "Photo Attachments", "UC-03", "lib/widgets/app_image_widget.dart, storage_service.dart", "TC-10"),
        ("FR-17", "Package Scanner", "UC-09", "lib/screens/scanner/smart_scanner_screen.dart, scanner_service.dart", "TC-12"),
        ("FR-18", "Prescription Scan", "UC-10", "lib/screens/scanner/scanner_review_screen.dart, scanner_service.dart", "TC-13"),
        ("FR-19", "Themes & Sounds", "UC-11", "lib/core/theme/app_theme.dart, lib/screens/settings/settings_screen.dart", "TC-15"),
        ("FR-20", "Family Sharing", "UC-12", "backend/database/schema.sql, backend/config/db.php (Proposed)", "TC-15"),
    ]
    create_table(doc, ["Req ID", "Feature Name", "Use Case", "Source Implementation Files", "Test Case"], rtm_data, [0.7, 1.1, 0.7, 3.07, 0.7])

    doc.add_page_break()

    # ---------------------------------------------------------
    # SECTION 13: ACCEPTANCE CRITERIA & TESTING OVERVIEW
    # ---------------------------------------------------------
    add_styled_heading(doc, "13. Acceptance Criteria and Testing Overview", level=1)
    add_styled_paragraph(doc,
        "Software quality verification follows a four-tiered testing strategy comprising Unit Tests (Dart test framework), Database Integration Tests (sqflite_common_ffi), UI Component Tests, and Manual System Acceptance Tests."
    )

    tc_headers = ["Test ID", "Test Scenario", "Execution Steps", "Expected Result", "Status"]
    tc_rows = [
        ["TC-01", "Registration Validation", "Submit empty name and 4-char password", "Validation errors displayed; submission blocked", "PASS"],
        ["TC-02", "Valid Login Flow", "Input valid email and registered password", "Navigates to MainShell; session persisted", "PASS"],
        ["TC-03", "Session Logout", "Tap Logout button in Settings Screen", "Preferences cleared; returns to Login Screen", "PASS"],
        ["TC-04", "Single Medicine Addition", "Enter 'Dolo 650', 650mg, Once daily, 08:00", "Record inserted into SQLite; 1 alarm scheduled", "PASS"],
        ["TC-05", "Multi-Card Creation", "Add 2 medicine cards in AddEdit screen and save", "Both medicines inserted in SQLite database", "PASS"],
        ["TC-06", "Toggle Medicine Active", "Switch active to paused in medicine details", "Status updated; alarm slots cancelled", "PASS"],
        ["TC-07", "Cascade Delete Test", "Delete medicine with 5 history log entries", "Medicine and all 5 history records purged", "PASS"],
        ["TC-08", "Exact Alarm Trigger", "Schedule reminder for current time + 1 min", "Notification banner sounds at exact minute", "PASS"],
        ["TC-09", "Log Dose 'TAKE'", "Tap 'TAKE' button on Home dashboard card", "Status set to taken; actualTime logged; progress updates", "PASS"],
        ["TC-10", "Photo File Attachment", "Capture photo from Camera and save medicine", "Photo saved to app docs dir; thumbnail renders", "PASS"],
        ["TC-11", "History Multi-Filter", "Filter history by 'Skipped' and custom date range", "List displays only matching skipped logs", "PASS"],
        ["TC-12", "Package OCR Recognition", "Scan packaging with text 'DOLO 650 mg'", "Auto-extracts name 'Dolo 650' and dosage '650 mg'", "PASS"],
        ["TC-13", "Prescription Parsing", "Scan prescription with 'Tab. Amox 500mg BD'", "Recognizes Amoxicillin, 500mg, Twice a day", "PASS"],
        ["TC-14", "Catalogue Auto-Complete", "Type 'Amox' in medicine name field", "Suggestions display 'Amoxicillin' and 'Amoxil'", "PASS"],
        ["TC-15", "Dark Theme Switch", "Select 'Dark' theme radio in Settings", "App re-renders instantly with dark color palette", "PASS"],
    ]
    create_table(doc, tc_headers, tc_rows, [0.7, 1.4, 1.8, 1.87, 0.5])

    # ---------------------------------------------------------
    # SECTION 14: LIMITATIONS & FUTURE ENHANCEMENTS
    # ---------------------------------------------------------
    add_styled_heading(doc, "14. Limitations and Future Enhancements", level=1)
    
    add_styled_heading(doc, "14.1 Current Implementation Baseline", level=2)
    add_styled_paragraph(doc, "• Implemented: Full local SQLite medicine CRUD with cascade foreign keys, multi-medicine card forms, custom frequency reminders, timezone exact alarms with device reboot support, daily dose progress tracking, intake status transitions, compliance history filtering, photo attachments with Web SQLite BLOB support, 700+ drug catalogue auto-complete, client OCR regex/catalogue parser with review screen, Light and Dark themes, and local account authentication.")

    add_styled_heading(doc, "14.2 Documented In-Progress and Planned Features", level=2)
    add_styled_paragraph(doc, "• In-Progress / Planned: Social OAuth (Google, Facebook, X) and Mobile SMS OTP interfaces currently display configuration dialogue specifications outlining required REST endpoints. PHP backend endpoints (bulk-create.php, extract-package.php, extract-prescription.php) and MySQL schema are authored but require live server hosting and client HTTP client wiring.")

    add_styled_heading(doc, "14.3 Future Architectural Roadmap", level=2)
    add_styled_paragraph(doc, "• Multi-Device Cloud Synchronization: Background bidirectional synchronization between local SQLite and remote MySQL using conflict-free timestamp resolution.")
    add_styled_paragraph(doc, "• Family Sharing & Caregiver Escalation: Automated push notifications sent to caregivers when elderly patients miss medication by more than 30 minutes.")
    add_styled_paragraph(doc, "• Cloud Vision AI OCR: Direct integration with Google Cloud Vision API for handwritten doctor prescription recognition.")
    add_styled_paragraph(doc, "• Drug-Drug Interaction Warning System: Automated cross-checking of scheduled medications against clinical interaction databases to warn patients of adverse combinations.")
    add_styled_paragraph(doc, "• Pharmacy Refill & Health Export: Inventory decrement tracking with low-stock refill reminders and PDF adherence report generation for medical consultations.")

    # ---------------------------------------------------------
    # SECTION 15: APPENDICES
    # ---------------------------------------------------------
    add_styled_heading(doc, "15. Appendices", level=1)

    add_styled_heading(doc, "Appendix A: Glossary of Medical and Technical Terms", level=2)
    app_a = [
        ("Adherence", "The extent to which a patient takes medications as prescribed by their healthcare provider."),
        ("Bioavailability", "The rate and extent to which the active drug substance is absorbed and becomes available at the site of drug action."),
        ("Dosage Form", "The physical form of a pharmaceutical product (e.g. tablet, capsule, suspension, injection, drops)."),
        ("Generic Name", "The official, non-proprietary chemical name of a drug ingredient (e.g. Paracetamol is the generic name for Dolo)."),
        ("PRAGMA foreign_keys", "SQLite command required to enable referential integrity and ON DELETE CASCADE constraints."),
        ("BroadcastReceiver", "Android component that receives and handles broadcast intents, such as device boot completion."),
        ("Impeller", "Flutter's modern, dedicated rendering runtime replacing Skia on iOS and modern Android."),
    ]
    create_table(doc, ["Term", "Technical & Clinical Definition"], app_a, [1.8, 4.47])

    add_styled_heading(doc, "Appendix B: Requirement ID Index", level=2)
    app_b = [
        ("FR-01 to FR-05", "User Authentication & Account Management (Registration, Login, Logout, Reset, OAuth/OTP)"),
        ("FR-06 to FR-12", "Medication Management & Catalogue (Add, Edit, View, Delete, Toggle, Search, Autocomplete)"),
        ("FR-13 to FR-15", "Reminder Scheduling, Intake Logging & History (Exact Alarms, Progress Ring, Multi-Filter)"),
        ("FR-16 to FR-18", "Visual Attachments & Smart Scanner (Photos, Packaging OCR, Prescription Parser, Review)"),
        ("FR-19 to FR-20", "System Appearance & Family Sharing (Light/Dark Theme, Audio Selection, Caregiver Sync)"),
        ("NFR-01 to NFR-09", "Non-Functional Quality Attributes (Performance, Reliability, Security, Usability, etc.)"),
        ("UC-01 to UC-12", "Formal System Use Cases and User Interaction Models"),
        ("BR-01 to BR-07", "Clinical and System Business Rules"),
        ("TC-01 to TC-15", "Quality Assurance Acceptance Test Cases"),
    ]
    create_table(doc, ["Requirement Group", "Covered Functional & Quality Scope"], app_b, [1.8, 4.47])

    add_styled_heading(doc, "Appendix C: Technical Implementation Notes", level=2)
    add_styled_paragraph(doc,
        "1. SQLite Version 3 Migration Strategy: Database migrations in StorageService are versioned via databaseVersion constant. Upgrades incrementally apply ALTER TABLE statements (adding imagePath in v2 and medicine_images BLOB table in v3) within try-catch blocks to prevent test corruption."
    )
    add_styled_paragraph(doc,
        "2. Deterministic Alarm Cancellation: Because notification IDs are generated mathematically via (medicineId.hashCode + index) & 0x7FFFFFFF, deleting or editing a medicine deterministically loops through indices 0 to 9, guaranteeing that all registered alarms are cancelled without requiring a separate alarm tracking table."
    )
    add_styled_paragraph(doc,
        "3. Cross-Platform Image Abstraction: The AppImage domain model encapsulates both File paths (native mobile) and Uint8List memory bytes (web), decoupling image rendering widgets from operating system file storage implementations."
    )

    # ---------------------------------------------------------
    # SAVE DOCUMENT
    # ---------------------------------------------------------
    output_dir = r"D:\MU\CPMAD\Project"
    os.makedirs(output_dir, exist_ok=True)
    docx_path = os.path.join(output_dir, "Medicine_Reminder_App_SRS.docx")
    pdf_path = os.path.join(output_dir, "Medicine_Reminder_App_SRS.pdf")

    print(f"Saving DOCX to: {docx_path}")
    doc.save(docx_path)
    print("DOCX successfully saved.")

    # Convert to PDF via Word COM
    print("Converting DOCX to PDF via Word COM Automation...")
    try:
        import win32com.client
        word = win32com.client.Dispatch("Word.Application")
        word.Visible = False
        doc_com = word.Documents.Open(os.path.abspath(docx_path))
        # FileFormat=17 represents wdFormatPDF
        doc_com.SaveAs(os.path.abspath(pdf_path), FileFormat=17)
        doc_com.Close(False)
        word.Quit()
        print(f"PDF successfully generated at: {pdf_path}")
    except Exception as e:
        print(f"Error generating PDF via Word COM: {e}")
        sys.exit(1)

    print("\nSRS Generation Complete!")
    print(f"DOCX: {docx_path} ({os.path.getsize(docx_path)} bytes)")
    print(f"PDF:  {pdf_path} ({os.path.getsize(pdf_path)} bytes)")

if __name__ == "__main__":
    build_srs()
