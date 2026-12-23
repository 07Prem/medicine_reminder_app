# -*- coding: utf-8 -*-
r"""
16-Page Academic SRS Generator for Medicine Reminder App
IEEE Std 830-1998 Compliant Specification
Outputs:
  - D:\MU\CPMAD\Project\Medicine_Reminder_App_SRS.docx
  - D:\MU\CPMAD\Project\Medicine_Reminder_App_SRS.pdf
"""

import os
import sys
import docx
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn

def set_cell_background(cell, hex_color):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{hex_color}"/>')
    tcPr.append(shd)

def set_cell_margins(cell, top=60, bottom=60, left=90, right=90):
    tcPr = cell._tc.get_or_add_tcPr()
    tcMar = OxmlElement('w:tcMar')
    for m, val in [('top', top), ('bottom', bottom), ('left', left), ('right', right)]:
        node = OxmlElement(f'w:{m}')
        node.set(qn('w:w'), str(val))
        node.set(qn('w:type'), 'dxa')
        tcMar.append(node)
    tcPr.append(tcMar)

def set_table_borders(table, color="D0D7DE", sz="4", val="single"):
    tblPr = table._tbl.tblPr
    borders = parse_xml(
        f'<w:tblBorders {nsdecls("w")}>'
        f'  <w:top w:val="{val}" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'  <w:bottom w:val="{val}" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'  <w:left w:val="none"/>'
        f'  <w:right w:val="none"/>'
        f'  <w:insideH w:val="{val}" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'  <w:insideV w:val="none"/>'
        f'</w:tblBorders>'
    )
    tblPr.append(borders)

def add_header_footer(doc):
    for section in doc.sections:
        section.top_margin = Inches(0.65)
        section.bottom_margin = Inches(0.65)
        section.left_margin = Inches(0.70)
        section.right_margin = Inches(0.70)
        section.page_width = Inches(8.27)   # A4
        section.page_height = Inches(11.69) # A4
        section.different_first_page_header_footer = True

        header = section.header
        hp = header.paragraphs[0]
        hp.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        hrun = hp.add_run("Medicine Reminder App — Software Requirements Specification (IEEE Std 830-1998)")
        hrun.font.name = "Calibri"
        hrun.font.size = Pt(8.0)
        hrun.font.color.rgb = RGBColor(120, 120, 120)

        footer = section.footer
        fp = footer.paragraphs[0]
        fp.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        frun = fp.add_run("Course Project: CPMAD | Marwadi University | Student ID: 92510133019")
        frun.font.name = "Calibri"
        frun.font.size = Pt(8.0)
        frun.font.color.rgb = RGBColor(120, 120, 120)

def h1(doc, text, space_before=6, space_after=2):
    p = doc.add_paragraph()
    p.paragraph_format.keep_with_next = True
    p.paragraph_format.space_before = Pt(space_before)
    p.paragraph_format.space_after = Pt(space_after)
    r = p.add_run(text)
    r.font.name = "Calibri"
    r.font.size = Pt(13)
    r.font.bold = True
    r.font.color.rgb = RGBColor(31, 73, 125)
    return p

def h2(doc, text, space_before=4, space_after=1):
    p = doc.add_paragraph()
    p.paragraph_format.keep_with_next = True
    p.paragraph_format.space_before = Pt(space_before)
    p.paragraph_format.space_after = Pt(space_after)
    r = p.add_run(text)
    r.font.name = "Calibri"
    r.font.size = Pt(10.5)
    r.font.bold = True
    r.font.color.rgb = RGBColor(41, 37, 33)
    return p

def para(doc, text="", bold_prefix="", space_after=2, font_size=8.5):
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(space_after)
    p.paragraph_format.line_spacing = 1.05
    if bold_prefix:
        r_pre = p.add_run(bold_prefix)
        r_pre.font.name = "Calibri"
        r_pre.font.size = Pt(font_size)
        r_pre.font.bold = True
        r_pre.font.color.rgb = RGBColor(25, 25, 25)
    if text:
        r_txt = p.add_run(text)
        r_txt.font.name = "Calibri"
        r_txt.font.size = Pt(font_size)
        r_txt.font.color.rgb = RGBColor(45, 45, 45)
    return p

def table(doc, headers, data_rows, col_widths=None, font_size=8.0, space_after=3):
    t = doc.add_table(rows=len(data_rows) + 1, cols=len(headers))
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    t.autofit = False
    set_table_borders(t)

    # Header Row
    for i, title in enumerate(headers):
        cell = t.rows[0].cells[i]
        cell.text = title
        set_cell_background(cell, "E8EEF5")
        set_cell_margins(cell, top=50, bottom=50, left=70, right=70)
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.LEFT
        for r in p.runs:
            r.font.name = "Calibri"
            r.font.size = Pt(font_size + 0.5)
            r.font.bold = True
            r.font.color.rgb = RGBColor(20, 45, 80)

    # Data Rows
    for r_idx, row_data in enumerate(data_rows):
        row_cells = t.rows[r_idx + 1].cells
        bg = "FFFFFF" if r_idx % 2 == 0 else "F9FBFC"
        for c_idx, val in enumerate(row_data):
            row_cells[c_idx].text = str(val)
            set_cell_background(row_cells[c_idx], bg)
            set_cell_margins(row_cells[c_idx], top=35, bottom=35, left=70, right=70)
            p = row_cells[c_idx].paragraphs[0]
            p.paragraph_format.line_spacing = 1.05
            p.alignment = WD_ALIGN_PARAGRAPH.LEFT
            for r in p.runs:
                r.font.name = "Calibri"
                r.font.size = Pt(font_size)
                r.font.color.rgb = RGBColor(40, 40, 40)

    if col_widths and len(col_widths) == len(headers):
        for row in t.rows:
            for idx, width in enumerate(col_widths):
                row.cells[idx].width = Inches(width)

    p_spacer = doc.add_paragraph()
    p_spacer.paragraph_format.space_before = Pt(0)
    p_spacer.paragraph_format.space_after = Pt(space_after)
    return t

def figure(doc, img_filename, fig_num, title, width_inches=4.8, space_after=3):
    img_path = os.path.join("scratch_diagrams", img_filename)
    if not os.path.exists(img_path):
        return
    p_img = doc.add_paragraph()
    p_img.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_img.paragraph_format.space_before = Pt(2)
    p_img.paragraph_format.space_after = Pt(1)
    p_img.paragraph_format.keep_with_next = True
    r_img = p_img.add_run()
    r_img.add_picture(img_path, width=Inches(min(width_inches, 6.4)))

    p_cap = doc.add_paragraph()
    p_cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_cap.paragraph_format.space_before = Pt(1)
    p_cap.paragraph_format.space_after = Pt(space_after)
    p_cap.paragraph_format.keep_with_next = True
    r_cap = p_cap.add_run(f"Figure {fig_num}: {title}")
    r_cap.font.name = "Calibri"
    r_cap.font.size = Pt(8.0)
    r_cap.font.bold = True
    r_cap.font.color.rgb = RGBColor(31, 73, 125)

def build_16page_srs():
    print("Building precise 15-16 Page SRS Document...")
    doc = Document()
    add_header_footer(doc)

    # =========================================================================
    # PAGE 1: TITLE & COVER PAGE
    # =========================================================================
    p_inst = doc.add_paragraph()
    p_inst.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_inst.paragraph_format.space_before = Pt(40)
    p_inst.paragraph_format.space_after = Pt(4)
    r_inst = p_inst.add_run("DEPARTMENT OF COMPUTER ENGINEERING & APPLICATIONS\nFACULTY OF TECHNOLOGY & COMPUTER APPLICATIONS\nMARWADI UNIVERSITY, RAJKOT, GUJARAT, INDIA")
    r_inst.font.name = "Calibri"
    r_inst.font.size = Pt(11)
    r_inst.font.bold = True
    r_inst.font.color.rgb = RGBColor(50, 50, 50)

    p_course = doc.add_paragraph()
    p_course.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_course.paragraph_format.space_after = Pt(45)
    r_course = p_course.add_run("Course: Cross-Platform Mobile Application Development (CPMAD)\nAcademic Year 2025–2026")
    r_course.font.name = "Calibri"
    r_course.font.size = Pt(10)
    r_course.font.italic = True
    r_course.font.color.rgb = RGBColor(90, 90, 90)

    p_title = doc.add_paragraph()
    p_title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_title.paragraph_format.space_before = Pt(30)
    p_title.paragraph_format.space_after = Pt(8)
    r_title = p_title.add_run("SOFTWARE REQUIREMENTS SPECIFICATION\n(SRS)")
    r_title.font.name = "Calibri"
    r_title.font.size = Pt(26)
    r_title.font.bold = True
    r_title.font.color.rgb = RGBColor(31, 73, 125)

    p_sub = doc.add_paragraph()
    p_sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_sub.paragraph_format.space_after = Pt(55)
    r_sub = p_sub.add_run("Medicine Reminder App\nA Local-First Medication Adherence & Smart Scanner Assistant")
    r_sub.font.name = "Calibri"
    r_sub.font.size = Pt(14)
    r_sub.font.color.rgb = RGBColor(184, 92, 56) # Terracotta Accent

    meta_table = doc.add_table(rows=6, cols=2)
    meta_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    set_table_borders(meta_table, color="B0C4DE")
    meta_data = [
        ("Document Standard:", "IEEE Std 830-1998 Recommended Practice for SRS"),
        ("Project Name:", "Medicine Reminder Mobile Application"),
        ("Prepared By:", "Prem Jethva (Enrollment / Student ID: 92510133019)"),
        ("Project Supervisor:", "Faculty Advisor / CPMAD Project Guide, Marwadi University"),
        ("Document Version:", "Version 1.0.0 (Release Build Baseline)"),
        ("Date of Submission:", "October 2026"),
    ]
    for idx, (lbl, val) in enumerate(meta_data):
        row = meta_table.rows[idx]
        c0, c1 = row.cells[0], row.cells[1]
        c0.width = Inches(2.2)
        c1.width = Inches(4.67)
        c0.text = lbl
        c1.text = val
        set_cell_background(c0, "F4F6F9")
        set_cell_background(c1, "FFFFFF")
        set_cell_margins(c0, top=70, bottom=70, left=100, right=100)
        set_cell_margins(c1, top=70, bottom=70, left=100, right=100)
        c0.paragraphs[0].runs[0].font.name = "Calibri"
        c0.paragraphs[0].runs[0].font.size = Pt(9.5)
        c0.paragraphs[0].runs[0].font.bold = True
        c0.paragraphs[0].runs[0].font.color.rgb = RGBColor(31, 73, 125)
        c1.paragraphs[0].runs[0].font.name = "Calibri"
        c1.paragraphs[0].runs[0].font.size = Pt(9.5)

    doc.add_page_break()

    # =========================================================================
    # PAGE 2: EXECUTIVE SUMMARY, REVISION HISTORY & TABLE OF CONTENTS
    # =========================================================================
    h1(doc, "Executive Summary")
    para(doc, "The Medicine Reminder App is a cross-platform mobile application engineered to combat patient medication non-adherence—a critical global healthcare challenge causing preventable medical complications and significant clinical expenditures. Built with Google Flutter (Dart ^3.12.2) and backed by an embedded SQLite database, the application operates on an offline-first paradigm. It guarantees punctuality through native exact alarm dispatching (surviving device restarts and low-power states), intuitive daily dosage tracking, and adherence history analytics. To minimize data entry friction, the app integrates an assistive Smart Scanner feature combining optical character recognition (OCR) and an indexed clinical drug catalogue (700+ formulations) to identify medicine packaging and parse multi-drug doctor prescriptions. A companion PHP 8.1 REST backend paired with MySQL 8.0 provides structured endpoints for multi-device sync and family caregiver sharing.", space_after=4)

    h1(doc, "Document Revision History")
    rev_headers = ["Version", "Release Date", "Document Status / Key Modifications", "Author / Reviewer"]
    rev_rows = [
        ["0.1.0", "2026-09-10", "Initial functional requirements draft, actor definitions, and entity models.", "Prem Jethva"],
        ["0.5.0", "2026-09-25", "Integrated SQLite schema v2, exact alarms, multi-card form, and UI workflows.", "Prem Jethva"],
        ["0.9.0", "2026-10-05", "Added Smart Scanner OCR specifications, drug catalogue autocomplete, and PHP API.", "Prem Jethva"],
        ["1.0.0", "2026-10-12", "Final college project submission baseline with complete IEEE sections and UML models.", "Prem Jethva"],
    ]
    table(doc, rev_headers, rev_rows, [0.8, 1.1, 3.77, 1.2], font_size=8.0, space_after=4)

    h1(doc, "Table of Contents")
    toc_data = [
        ["1. Introduction", "1.1 Purpose, 1.2 Scope, 1.3 Intended Audience, 1.4 Conventions, 1.5 Glossary, 1.6 References", "Page 3"],
        ["2. Overall Description", "2.1 Perspective & Context, 2.2 Objectives, 2.3 Functions, 2.4 User Classes, 2.5 Environment, 2.6 Constraints", "Page 4"],
        ["3. Features & Requirements", "3.1 FR Matrix, 3.2 Subsystem Requirements (FR-01 to FR-20: Auth, Meds, Alarms, Logs, OCR, Themes, Family)", "Page 5–7"],
        ["4. External Interfaces", "4.1 UI Design System, 4.2 Hardware, 4.3 Software, 4.4 Communications, 4.5 Device Permissions", "Page 8"],
        ["5. Non-Functional Reqs", "NFR-01 to NFR-09: Latency, Reliability, Security, Usability, Maintainability, Compatibility, Scalability, ACID", "Page 9"],
        ["6. Use Cases & Interactions", "6.1 Use Cases Table (UC-01 to UC-12), Activity Diagrams, Sequence Diagrams, State Lifecycle", "Page 10–11"],
        ["7. Data Requirements", "7.1 SQLite Schema (medicines, history, images), 7.2 SharedPreferences, 7.3 Proposed MySQL Schema", "Page 12"],
        ["8. System Architecture", "8.1 Clean Layered Architecture Breakdown, Class Diagram, Component & Deployment Diagrams", "Page 13"],
        ["9. Business Rules", "BR-01 to BR-07: Minimum ID, Chronology, Cascade Deletion, Auto-Missed, OCR Non-Invention", "Page 13"],
        ["10. Error Handling", "Mitigation for Database Locks, Permission Revocation, Broken Camera, Unreadable OCR, Network Offline", "Page 14"],
        ["11. Security & Privacy", "Sandboxed Storage, Medical Data Confidentiality, Production Keystore, Server API Key Isolation", "Page 14"],
        ["12. Traceability Matrix", "Complete RTM Table: Business Goals -> Functional Requirements -> Use Cases -> Source Code -> Tests", "Page 14"],
        ["13. Testing Overview", "Four-Tiered Testing Strategy & Comprehensive QA Acceptance Test Suite (TC-01 through TC-15)", "Page 15"],
        ["14. Limitations & Roadmap", "14.1 Current Baseline, 14.2 Documented In-Progress REST APIs, 14.3 Multi-Device Sync & Vision AI", "Page 15"],
        ["15. Appendices & Sign-Off", "Appendix A: Glossary, Appendix B: ID Index, Appendix C: Implementation Notes, Academic Sign-Off", "Page 16"],
    ]
    table(doc, ["Section Title", "Covered Subsection Scope", "Page"], toc_data, [1.6, 4.57, 0.7], font_size=7.5, space_after=2)

    doc.add_page_break()

    # =========================================================================
    # PAGE 3: SECTION 1 — INTRODUCTION
    # =========================================================================
    h1(doc, "1. Introduction")
    h2(doc, "1.1 Purpose")
    para(doc, "This Software Requirements Specification (SRS) establishes the formal functional and non-functional requirements for the Medicine Reminder App, developed for the Cross-Platform Mobile Application Development (CPMAD) curriculum at Marwadi University. It provides an authoritative technical reference for evaluators, software engineers, and QA testers, covering both the existing Flutter/SQLite baseline and planned PHP/MySQL cloud extensions.")

    h2(doc, "1.2 Scope")
    para(doc, "The Medicine Reminder App is a mobile personal health application designed to ensure strict adherence to complex medication regimens. Operating primarily offline-first on Android and iOS devices (with web preview support), it stores medication data locally in SQLite, dispatches exact alarms through the host OS AlarmManager, tracks intake compliance, and offers a Smart Scanner feature that parses packaging text and doctor prescriptions using catalogue-assisted OCR. Boundary interfaces define planned REST integrations for social authentication and caregiver sharing.")

    h2(doc, "1.3 Intended Audience")
    para(doc, "• Academic Evaluators & Mentors: Assessing engineering rigor, architectural cleanliness, IEEE compliance, and code quality.\n• Mobile Application Engineers: Maintaining and enhancing client Flutter widgets, State Providers, and SQLite services.\n• Backend Developers: Implementing REST API endpoints (PHP 8.1 / MySQL 8.0) and cloud OCR microservices.\n• Software Quality Assurance Testers: Formulating test matrices, automated unit suites, and manual acceptance verifications.")

    h2(doc, "1.4 Document Conventions")
    para(doc, "This document strictly adheres to the IEEE Std 830-1998 standard. Unique identifiers tag all entities: FR-xx (Functional Requirements), NFR-xx (Non-Functional Requirements), UC-xx (Use Cases), BR-xx (Business Rules), and TC-xx (Test Cases). Priorities are classified as High (core mandatory), Medium (supporting operational), or Low (enhancements / proposed cloud).")

    h2(doc, "1.5 Definitions, Acronyms, and Abbreviations")
    def_data = [
        ["SRS", "Software Requirements Specification", "Formal technical document specifying system behavior, constraints, and qualities."],
        ["CPMAD", "Cross-Platform Mobile App Dev", "University course curriculum focused on multi-platform mobile technologies (Flutter/Dart)."],
        ["SQLite", "Structured Query Language Lite", "Self-contained, serverless, zero-configuration transactional SQL database engine."],
        ["REST", "Representational State Transfer", "Stateless client-server architecture communicating via HTTP verbs with JSON payloads."],
        ["OCR", "Optical Character Recognition", "Electronic conversion of images of typed or handwritten text into machine-encoded strings."],
        ["ACID", "Atomicity, Consistency, Isolation, Durability", "Relational database transaction guarantees ensuring reliable data state changes."],
        ["OD / BD", "Omni Die / Bis in Die", "Latin clinical prescription abbreviations meaning 'Once a day' and 'Twice a day'."],
        ["TDS / QID", "Ter Die Sumendum / Quater in Die", "Latin clinical prescription abbreviations meaning 'Three times daily' and 'Four times daily'."],
        ["SOS / HS", "Si Opus Sit / Hora Somni", "Clinical abbreviations meaning 'Take as needed' and 'Take at bedtime'."],
    ]
    table(doc, ["Term", "Full Expansion", "Engineering Definition & Context"], def_data, [0.9, 1.8, 4.17], font_size=7.5, space_after=3)

    h2(doc, "1.6 References")
    para(doc, "1. IEEE Std 830-1998: IEEE Recommended Practice for Software Requirements Specifications, IEEE Computer Society, 1998.\n2. Flutter Framework Documentation & Dart SDK Specifications (v3.12+), Google LLC, 2024. https://docs.flutter.dev/\n3. Android Exact Alarm Scheduling and Battery Optimization (API 31+), Google LLC. https://developer.android.com/training/scheduling/alarms\n4. SQLite Database Engine Specification & PRAGMA Directives, SQLite Development Team. https://www.sqlite.org/docs.html")

    doc.add_page_break()

    # =========================================================================
    # PAGE 4: SECTION 2 — OVERALL DESCRIPTION
    # =========================================================================
    h1(doc, "2. Overall Description")
    h2(doc, "2.1 Product Perspective & Context Boundary")
    para(doc, "The Medicine Reminder App is an autonomous personal health management client. In its current release baseline, the app functions as a self-contained mobile system on Android and iOS devices, with secondary support for Web platforms. The client manages its entire data lifecycle on the host device. A planned second phase introduces a companion PHP 8.1 REST backend paired with MySQL 8.0, designed to enable multi-device synchronization, caregiver visibility, and cloud-assisted OCR recognition.")
    figure(doc, "fig01_context.png", "1", "System Context Diagram", width_inches=4.4, space_after=2)

    h2(doc, "2.2 Product Objectives")
    para(doc, "• Punctual Medication Adherence: Deliver deterministic, exact-time alarms that fire reliably even when device is locked or rebooted.\n• Zero-Friction Data Entry: Accelerate medicine setup via a 700+ drug catalogue autocomplete and camera OCR packaging/prescription scanning.\n• Visual Adherence Accountability: Display real-time progress indicators (today's taken vs pending doses) and comprehensive compliance logs.\n• Complete Data Privacy: Function 100% autonomously without mandatory remote server connectivity or third-party tracking.")

    h2(doc, "2.3 Product Functions Summary")
    para(doc, "1. Authentication & Session Management: Client registration, local validation, and SharedPreferences session persistence.\n2. Medication Profile Management: Full CRUD operations for medicines with multi-card creation, dosages, frequencies, and photos.\n3. Alarm Scheduling Engine: Native Android NotificationChannels, exact AlarmManager registration, and reboot receiver.\n4. Intake Logging & Adherence History: Daily dose logging (taken/skipped/missed), compliance ring, and multi-criteria filters.\n5. Smart Medicine & Prescription Scanner: Assistive camera/gallery capture, regex strength/form extraction, and review screen.\n6. UI Customization & Data Maintenance: Terracotta Light/Dark theme switching, custom alarm sounds, and danger zone reset.")

    h2(doc, "2.4 User Classes and Characteristics")
    para(doc, "• Primary Patient (Standard User): Managing active prescriptions; requires streamlined navigation and high-visibility reminders.\n• Elderly / Visually Impaired Patient: Needs high-contrast typography, large touch targets (48x48dp), and one-tap 'TAKE' actions.\n• Family Caregiver (Proposed User Class): Monitoring dependent adherence via planned multi-user group linking and missed dose push alerts.")

    h2(doc, "2.5 Operating Environment & Constraints")
    para(doc, "• Client OS: Android 8.0 (API 26) through Android 15 (API 35); iOS 12.0+; Modern desktop browsers (Chromium/WebKit).\n• Hardware: Minimum 2 GB RAM, 50 MB storage, auto-focus camera sensor (>= 5.0 MP), hardware RTC oscillator.\n• Constraints: Exact alarms require SCHEDULE_EXACT_ALARM on Android 12+; image paths must be relative to preserve sandbox integrity.")

    doc.add_page_break()

    # =========================================================================
    # PAGE 5: ARCHITECTURE OVERVIEW & FUNCTIONAL REQUIREMENTS MATRIX
    # =========================================================================
    h1(doc, "2.6 System Architecture Overview")
    para(doc, "The application adopts a clean, layered architecture separating Presentation (Flutter Material 3), State Management (Provider ChangeNotifier), Data Repositories, Core Platform Services, Local Storage, and Proposed Cloud Tier.")
    figure(doc, "fig02_architecture.png", "2", "Layered System Software Architecture Diagram", width_inches=4.3, space_after=2)

    h1(doc, "3. System Features and Functional Requirements Overview")
    para(doc, "The twenty functional requirements are summarized in the master matrix below, categorized across six primary subsystems:")
    fr_matrix = [
        ["FR-01", "Account Registration", "Authentication", "High", "Validates name/email/password; saves local user credential in SharedPreferences."],
        ["FR-02", "Login & Session Persistence", "Authentication", "High", "Authenticates user against stored credentials; maintains persistent login session."],
        ["FR-03", "Logout & Invalidation", "Authentication", "High", "Clears active session keys and redirects user back to LoginScreen."],
        ["FR-04", "Password Recovery", "Authentication", "Medium", "Specification for email token reset flow via planned POST /api/auth/forgot_password.php."],
        ["FR-05", "Social OAuth & Mobile OTP", "Authentication", "Low", "UI boundaries and REST specifications for Google, Facebook, X, and SMS OTP."],
        ["FR-06", "Add Medicine Record", "Medication", "High", "Single & dynamic multi-card addition with name, dosage, form, frequency, dates, stock."],
        ["FR-07", "Edit Medicine Details", "Medication", "High", "Modifies medicine attributes and automatically reschedules associated native alarms."],
        ["FR-08", "View Medicine Details", "Medication", "High", "Renders full medicine dossier, compliance stats, attached photo, and action controls."],
        ["FR-09", "Delete Medicine Record", "Medication", "High", "Purges medicine, cancels alarm slots, deletes photos, and cascade deletes history logs."],
        ["FR-10", "Toggle Active / Paused", "Medication", "Medium", "Suspends notifications when paused; restores exact alarms when resumed."],
        ["FR-11", "Medicine Search & Filter", "Medication", "Medium", "Real-time query matching by medicine name and status chips (All, Active, Paused)."],
        ["FR-12", "Drug Autocomplete", "Medication", "High", "Instant autocomplete querying against 700+ Indian brand & generic drug catalogue."],
        ["FR-13", "Reminder Alarms Engine", "Reminders", "High", "Schedules exact timezone-aware native alarms with reboot persistence receiver."],
        ["FR-14", "Intake Dose Logging", "Intake / Logs", "High", "Marks doses taken/skipped/missed; records actual timestamps; updates daily progress ring."],
        ["FR-15", "Adherence History Review", "Intake / Logs", "High", "Displays historical log timeline with multi-criteria status, drug, and date range filters."],
        ["FR-16", "Medicine Photo Capture", "Smart Scanner", "Medium", "Captures or selects packaging photo; saves to sandboxed docs directory or Web BLOB."],
        ["FR-17", "Package Recognition (OCR)", "Smart Scanner", "High", "Extracts brand name, strength (e.g. 650mg), form, and manufacturer from packaging."],
        ["FR-18", "Prescription Parsing (OCR)", "Smart Scanner", "High", "Parses multi-drug prescriptions, clinical abbreviations (OD/BD/TDS/HS), and flags uncertain text."],
        ["FR-19", "Appearance & Themes", "Settings", "Medium", "Toggles Warm Sand Light (#F6F1E8) and Dark (#181513) palettes; selects alarm tones."],
        ["FR-20", "Family Caregiver Sync", "Family (Proposed)", "Low", "Generates family invite codes, syncs intake logs, and dispatches missed dose alerts."],
    ]
    table(doc, ["Req ID", "Feature Name", "Category", "Priority", "Operational Summary & Expected Result"], fr_matrix, [0.6, 1.3, 0.9, 0.6, 3.47], font_size=7.0, space_after=2)

    doc.add_page_break()

    # =========================================================================
    # PAGE 6: SECTION 3 — DETAILED FUNCTIONAL REQUIREMENTS (PART 1)
    # =========================================================================
    h1(doc, "3.1 Detailed Functional Requirements — Authentication & Medication")
    para(doc, "This section specifies the formal operational preconditions, execution sequences, and acceptance criteria for Subsystems 1 and 2.")

    h2(doc, "Subsystem 1: User Authentication & Account Management (FR-01 to FR-05)")
    fr_auth_data = [
        ["FR-01", "Registration", "User enters name, email, password", "Validates email format & password length (>=6 chars); checks duplicate; writes 'user_<email>' to SharedPreferences; auto-logs in.", "Account created; user redirected to MainShell dashboard; zero duplicate emails permitted."],
        ["FR-02", "Login & Session", "User enters email and password", "Queries 'user_<email>'; compares passwords; sets 'is_logged_in'=true and 'current_user_email'; initializes MedicineProvider.", "Session persists across app restarts; invalid credentials display clear localized error."],
        ["FR-03", "Logout", "User taps Logout in Settings", "Sets 'is_logged_in'=false; clears active user keys; resets provider state; routes to LoginScreen.", "Session completely terminated; subsequent launches prompt for login."],
        ["FR-04", "Password Reset", "User enters email in ForgotPassword", "Checks account existence; displays configuration specifications for planned POST /api/auth/forgot_password.php endpoint.", "User informed of reset instructions; system prepared for SMTP mailer integration."],
        ["FR-05", "Social / OTP", "User selects Google/FB/X/Mobile OTP", "Displays dialog specifying required OAuth token exchange and SMS OTP verification endpoints on PHP backend.", "UI cleanly separates authentication options without creating non-functional cloud mocks."],
    ]
    table(doc, ["ID", "Feature", "Preconditions", "Execution Steps & System Handling", "Acceptance Criteria"], fr_auth_data, [0.6, 0.9, 1.2, 2.47, 1.7], font_size=7.2, space_after=3)

    h2(doc, "Subsystem 2: Medication Profile & Catalogue Management (FR-06 to FR-12)")
    fr_med_data = [
        ["FR-06", "Add Medicine", "User on AddEditMedicineScreen", "Validates non-empty name & dosage; supports '+ Add Another Medicine' dynamic multi-cards; saves to SQLite 'medicines' table; schedules exact alarm slots.", "Medicines saved with unique UUIDs; independent start/end dates, quantities, and attached photos."],
        ["FR-07", "Edit Medicine", "Medicine exists in database", "Populates form with existing attributes; saves updates to SQLite; deterministically cancels old alarms and reschedules new alarm times.", "All field changes reflected instantly across UI; zero orphan alarm notifications remain."],
        ["FR-08", "View Details", "User selects medicine card", "Loads medicine record, image cache, and intake history stats; displays dosage, frequency, reminder times, stock, and instructions.", "Complete medicine dossier rendered with active status badge and compliance log."],
        ["FR-09", "Delete Medicine", "User taps Delete in details", "Executes SQLite DELETE ON medicines; PRAGMA foreign_keys triggers ON DELETE CASCADE on history; purges alarms and image files.", "Medicine and all history records purged; zero orphaned alarms or image files left on disk."],
        ["FR-10", "Toggle Status", "User toggles Active/Paused", "Updates 'isActive' in SQLite; if active -> schedules alarms; if paused -> cancels notification slots deterministically.", "Paused medicines do not trigger alarms; status updates reactively on dashboard."],
        ["FR-11", "Search & Filter", "User on MedicinesScreen", "Queries local medicine list using case-insensitive substring matching; filters by status chips ('All', 'Active', 'Inactive').", "Search responds in < 50ms; clearing query instantly restores complete list."],
        ["FR-12", "Drug Autocomplete", "User types >= 1 char in name field", "MedicineRecommendationService queries 700+ Indian brand & generic drug catalogue; prioritizes prefix matches, then substrings.", "Provides instant suggestions (e.g. 'd' -> Dolo, 'par' -> Paracetamol); auto-selects form."],
    ]
    table(doc, ["ID", "Feature", "Preconditions", "Execution Steps & System Handling", "Acceptance Criteria"], fr_med_data, [0.6, 0.9, 1.2, 2.47, 1.7], font_size=7.2, space_after=2)

    doc.add_page_break()

    # =========================================================================
    # PAGE 7: SECTION 3 — DETAILED FUNCTIONAL REQUIREMENTS (PART 2)
    # =========================================================================
    h1(doc, "3.2 Detailed Functional Requirements — Alarms, Logs, Scanner & Settings")
    para(doc, "This section specifies the formal operational requirements for Subsystems 3, 4, 5, and 6.")

    h2(doc, "Subsystem 3 & 4: Reminder Scheduling & Intake History (FR-13 to FR-15)")
    fr_alarm_data = [
        ["FR-13", "Reminder Alarms Engine", "Medicine has active status & times", "Converts 'HH:mm' strings to next upcoming DateTime; registers with Android NotificationManager via exactAllowWhileIdle; sets daily recurring flag.", "Alarm sounds at exact minute even in Doze mode; survives device restarts via ScheduledNotificationBootReceiver."],
        ["FR-14", "Intake Dose Logging", "Daily intake records generated", "User taps 'TAKE' or 'SKIP'; updates status and actual timestamp in SQLite 'history'; recalculates todayProgress percentage ring.", "Status persists; taken dose increments ring (e.g. 3/4 = 75%); past unacknowledged doses mark 'missed'."],
        ["FR-15", "History Review & Filters", "History records exist in SQLite", "Loads history table ordered by date DESC, scheduledTime ASC; user filters by status chips ('All','Taken','Skipped','Missed') and date range.", "Filtered timeline renders instantly with compliance badges; handles timezone changes cleanly."],
    ]
    table(doc, ["ID", "Feature", "Preconditions", "Execution Steps & System Handling", "Acceptance Criteria"], fr_alarm_data, [0.6, 1.1, 1.2, 2.37, 1.6], font_size=7.2, space_after=3)

    h2(doc, "Subsystem 5 & 6: Smart Scanner, Appearance & Family Caregiver (FR-16 to FR-20)")
    fr_scan_data = [
        ["FR-16", "Medicine Photo Capture", "User taps photo in AddEditScreen", "ImagePicker opens Camera or Gallery; image scaled to max 600x600; saved to app documents dir; relative path stored in SQLite (or Web BLOB).", "Photo attaches cleanly to medicine; renders in details and list views; handles permission denial gracefully."],
        ["FR-17", "Package Recognition", "User opens Smart Scanner (Package)", "Captures packaging; extracts strength regex (e.g. '650 mg') and form ('Tablet'); matches brand against catalogue; review screen allows edits.", "Accurately extracts dosage and form; flags uncertainty; populates confirmed data into Add Medicine form."],
        ["FR-18", "Prescription Parsing", "User opens Smart Scanner (Prescription)", "Parses multi-drug prescription lines; identifies abbreviations (OD, BD, TDS, QID, SOS, HS) and food timings; flags unreadable lines as 'Needs confirmation'.", "Converts multi-drug prescription into individual creation cards; never invents clinical schedules."],
        ["FR-19", "Appearance & Themes", "User navigates to Settings", "User selects 'Light' or 'Dark' radio; updates Provider and SharedPreferences; MaterialApp rebuilds with Terracotta tokens (#B85C38 / #D47A55).", "Zero UI flickering during theme switch; contrast maintains WCAG AA; sound preference persists."],
        ["FR-20", "Family Caregiver Sync", "Cloud backend active (Proposed)", "Generates 6-digit family invite code; links caregiver to patient; syncs intake logs; dispatches push alert if dose missed by > 30 minutes.", "Caregivers gain adherence transparency; complete REST endpoints and MySQL tables documented."],
    ]
    table(doc, ["ID", "Feature", "Preconditions", "Execution Steps & System Handling", "Acceptance Criteria"], fr_scan_data, [0.6, 1.1, 1.2, 2.37, 1.6], font_size=7.2, space_after=2)

    doc.add_page_break()

    # =========================================================================
    # PAGE 8: SECTION 4 — EXTERNAL INTERFACE REQUIREMENTS
    # =========================================================================
    h1(doc, "4. External Interface Requirements")
    h2(doc, "4.1 User Interfaces & Design System")
    para(doc, "The Medicine Reminder App UI is built upon Google Material Design 3, styled with a warm medical aesthetic avoiding cold, sterile clinical blues in favor of comforting earth tones:")
    para(doc, "• Primary Brand Token: Terracotta (#B85C38 Light, #D47A55 Dark) conveying warmth, approachability, and reliability.\n• Background & Surfaces: Warm Sand (#F6F1E8) background with Cream (#FFFDFC) cards in Light Mode; Deep Charcoal (#181513) with Elevated Surface (#24201D) in Dark Mode.\n• Semantic Status Colors: Muted Olive/Gold (#B7A45B) for Taken/Success, Warm Amber (#E7A83E) for Pending/Accent, and Crimson (#B94A48) for Missed/Error.\n• Screen Navigation Hierarchy: MainShell bottom navigation hosts Home (Dashboard & Intake Ring), Medicines (Catalogue & Search), History (Compliance Timeline), and Settings (Themes, Sounds, Reset). AddEditMedicineScreen and SmartScannerScreen open as full-screen modal flows.")

    h2(doc, "4.2 Hardware Interfaces")
    para(doc, "• Optical Camera Sensor: Accessed via camera/image_picker plugins; requires autofocus and minimum 5.0 MP resolution for packaging/prescription OCR.\n• Audio & Haptic Transducers: Utilized by notification channels to trigger custom audible tones and vibration pulses at scheduled alarm minutes.\n• Hardware Real-Time Clock (RTC): Provides low-power timestamp interrupts enabling OS AlarmManager to wake the CPU from deep sleep.")

    h2(doc, "4.3 Software Interfaces")
    para(doc, "• Flutter Framework (SDK ^3.12.2): Renders widget trees via Impeller/Skia graphics pipelines at a consistent 60 FPS.\n• SQLite Engine (sqflite v2.3.3): Embedded relational database delivering ACID compliance on native Android and iOS.\n• Local Notifications Plugin (v17.2.1): Platform-channel bridge to Android NotificationManager and iOS UNUserNotificationCenter.\n• Path Provider (v2.1.2): Resolves platform-specific sandboxed document paths (getApplicationDocumentsDirectory).")

    h2(doc, "4.4 Communication Interfaces")
    para(doc, "For planned cloud backend communications (PHP 8.1 / MySQL 8.0), the client communicates over HTTPS (TLS 1.3), passing UTF-8 encoded JSON payloads with standard Authorization: Bearer <token> headers.")

    h2(doc, "4.5 Mobile Operating System Permissions")
    perm_headers = ["Android Permission Identifier", "Protection Level", "Purpose & Architectural Justification in Application"]
    perm_rows = [
        ["POST_NOTIFICATIONS", "Dangerous (Runtime)", "Required on Android 13+ (API 33+) to display visual reminders and dose alert notifications."],
        ["SCHEDULE_EXACT_ALARM", "Normal / Special", "Required on Android 12+ (API 31+) to register exact deterministic medication alarm intents."],
        ["RECEIVE_BOOT_COMPLETED", "Normal", "Allows ScheduledNotificationBootReceiver to reschedule all active alarms on device reboot."],
        ["CAMERA", "Dangerous (Runtime)", "Enables user to photograph physical medicine packaging and doctor prescriptions for OCR."],
        ["READ_MEDIA_IMAGES", "Dangerous (Runtime)", "Required on Android 13+ to select existing prescription photos from device gallery."],
    ]
    table(doc, perm_headers, perm_rows, [1.8, 1.3, 3.77], font_size=7.5, space_after=2)

    doc.add_page_break()

    # =========================================================================
    # PAGE 9: SECTION 5 — NON-FUNCTIONAL REQUIREMENTS
    # =========================================================================
    h1(doc, "5. Non-Functional Requirements")
    para(doc, "Non-functional requirements define the quality attributes, performance benchmarks, security guarantees, and operational limits of the Medicine Reminder App.")

    nfr_data = [
        ["NFR-01", "Performance & Latency", "Database read/write queries must execute in < 100ms. Cold launch to interactive dashboard must complete in < 2.0s on mid-range devices (Snapdragon 680). UI rendering must maintain consistent 60 FPS without jank."],
        ["NFR-02", "Reliability & Survivability", "Alarm scheduling system must maintain MTBF > 720 hours. All active medication alarms must survive device reboots and OS Doze/battery optimization cycles via the ScheduledNotificationBootReceiver."],
        ["NFR-03", "Security & Data Sandboxing", "All medication profiles, logs, and photos must be restricted to application-private sandboxed directories (/data/user/0/<pkg>/app_flutter). User passwords in SharedPreferences must be hashed using SHA-256 in production."],
        ["NFR-04", "Usability & Accessibility", "Body text contrast must achieve >= 4.5:1 compliant with WCAG 2.1 Level AA. Interactive touch targets must meet minimum 48x48 dp. All primary workflow tasks must be achievable within <= 3 taps from dashboard."],
        ["NFR-05", "Maintainability & Modularity", "Dart codebase must strictly adhere to the layered repository pattern. Separation of concerns must isolate presentation widgets from business logic (ChangeNotifierProvider) and data persistence (StorageService)."],
        ["NFR-06", "Platform Compatibility", "Uniform functionality across Android 8.0 (API 26) through Android 15 (API 35), iOS 12.0+, and Modern Web. ResponsiveContainer must adapt dynamically across screen widths from 360dp to 840dp+ tablets."],
        ["NFR-07", "Scalability & Capacity", "SQLite schema must support at least 500 active medicines and 50,000 historical intake log records without query degradation exceeding 150ms. Indexes must be enforced on 'medicineId' and 'date' columns."],
        ["NFR-08", "Data Integrity & ACID", "Relational integrity enforced via SQLite Foreign Keys with ON DELETE CASCADE. Multi-card medicine creation and bulk imports must execute within atomic database transactions with rollback capability on failure."],
        ["NFR-09", "Offline Autonomy & Uptime", "Core reminder scheduling, dosage tracking, intake logging, and catalogue autocomplete must operate with 100% availability in complete airplane/offline mode. Planned cloud services target 99.5% operational uptime."],
    ]
    table(doc, ["NFR ID", "Quality Dimension", "Measurable Specification & Verification Criteria"], nfr_data, [0.8, 1.6, 4.47], font_size=7.5, space_after=2)

    doc.add_page_break()

    # =========================================================================
    # PAGE 10: SECTION 6 — USE CASE MODELING & ACTIVITY DIAGRAMS
    # =========================================================================
    h1(doc, "6. Use Cases and Dynamic Behavioral Models")
    para(doc, "This section defines the formal use case specifications mapping user actions to functional requirements, accompanied by behavioral interaction models.")

    uc_data = [
        ["UC-01", "User Login & Session", "Primary Patient", "App launched; account exists", "Patient logs in; preferences loaded; dashboard displayed.", "FR-02"],
        ["UC-02", "Register User Account", "Primary Patient", "App launched; unauthenticated", "New user credentials validated and saved locally.", "FR-01"],
        ["UC-03", "Add Medicine Record", "Primary Patient", "Authenticated; on Meds view", "Medicine saved to SQLite; alarms scheduled in AlarmManager.", "FR-06, FR-12, FR-13"],
        ["UC-04", "Edit Medicine Details", "Primary Patient", "Medicine exists in database", "Attributes updated; old alarms cancelled; new alarms set.", "FR-07, FR-13"],
        ["UC-05", "Delete Medicine Record", "Primary Patient", "Medicine exists in database", "Medicine, history logs, alarms, and photos purged.", "FR-09"],
        ["UC-06", "Receive Reminder Alert", "System Clock", "Alarm timestamp reached by OS", "Notification banner sounds with custom audio & vibration.", "FR-13"],
        ["UC-07", "Log Intake (Take/Skip)", "Primary Patient", "Pending dose available today", "Status logged in SQLite; compliance ring updates.", "FR-14"],
        ["UC-08", "Review Adherence History", "Primary Patient", "History records exist in SQLite", "Filtered history timeline rendered on screen.", "FR-15"],
        ["UC-09", "Scan Package (OCR)", "Primary Patient", "Camera permission granted", "Packaging text extracted; form pre-filled via review screen.", "FR-16, FR-17"],
        ["UC-10", "Scan Prescription (OCR)", "Primary Patient", "Camera permission granted", "Multi-drug items parsed; editable cards pre-filled.", "FR-16, FR-18"],
        ["UC-11", "Toggle Theme / Sounds", "Primary Patient", "On Settings Screen", "Theme toggled; preference saved in SharedPreferences.", "FR-19"],
        ["UC-12", "Family Caregiver Sync", "Caregiver / Patient", "Cloud backend active (Proposed)", "Caregiver linked; missed dose escalation alerts dispatched.", "FR-20"],
    ]
    table(doc, ["Use Case ID", "Use Case Title", "Primary Actor", "Preconditions", "Postconditions / Expected Outcome", "Mapped FR IDs"], uc_data, [0.6, 1.2, 0.8, 1.1, 2.47, 0.7], font_size=7.2, space_after=2)

    figure(doc, "fig03_use_case.png", "3", "Complete Use Case Diagram", width_inches=4.2, space_after=2)
    figure(doc, "fig05_activity_add_medicine.png", "4", "Activity Diagram for Adding a Medicine Record", width_inches=4.0, space_after=2)

    doc.add_page_break()

    # =========================================================================
    # PAGE 11: SECTION 6 (CONT.) — DYNAMIC BEHAVIORAL & SEQUENCE MODELS
    # =========================================================================
    h1(doc, "6.1 Detailed Interaction Sequences and State Lifecycle")
    para(doc, "The dynamic models below illustrate the runtime interactions between user actions, presentation screens, state providers, local SQLite persistence, and OS notification channels.")

    figure(doc, "fig06_activity_reminder.png", "5", "Activity Diagram for Setting & Receiving Alarms", width_inches=3.7, space_after=2)
    figure(doc, "fig07_activity_scanner.png", "6", "Activity Diagram for Smart Medicine & Prescription Scanner", width_inches=3.7, space_after=2)
    figure(doc, "fig13_seq_add_medicine.png", "7", "Sequence Diagram for Adding a Medicine & Scheduling Notifications", width_inches=4.0, space_after=2)
    figure(doc, "fig14_seq_reminder.png", "8", "Sequence Diagram for Exact Alarm Trigger & Dose Logging", width_inches=4.0, space_after=2)

    doc.add_page_break()

    # =========================================================================
    # PAGE 12: SECTION 7 — DATA REQUIREMENTS & DATABASE ARCHITECTURE
    # =========================================================================
    h1(doc, "7. Data Requirements and Database Architecture")
    para(doc, "Data requirements encompass the local embedded SQLite database (medicine_reminder.db Version 3), SharedPreferences key-value storage, and the proposed multi-tenant MySQL cloud schema (medicine_reminder_db).")

    figure(doc, "fig09_dfd_lvl0.png", "9", "Data Flow Diagram (DFD Level 0 Context Overview)", width_inches=3.9, space_after=2)
    figure(doc, "fig11_erd.png", "10", "Entity-Relationship Diagram (ERD)", width_inches=3.7, space_after=2)

    h2(doc, "7.1 Local SQLite Database Schema (medicine_reminder.db)")
    para(doc, "Table 7.1: SQLite Table 'medicines' (Primary Medication Entity)", bold_prefix="Schema Definition: ")
    med_cols = [
        ["id", "TEXT (PK)", "UUID String (e.g. 550e8400-e29b...)"],
        ["name", "TEXT NOT NULL", "Brand / trade name (e.g. 'Dolo 650')"],
        ["dosage", "TEXT NOT NULL", "Dose strength (e.g. '1 Tablet (650 mg)')"],
        ["type", "TEXT NOT NULL", "Form: Tablet, Capsule, Syrup, Drops, etc."],
        ["frequency", "TEXT NOT NULL", "Once a day, Twice a day, Custom, etc."],
        ["reminderTimes", "TEXT NOT NULL", "Comma-separated times (e.g. '08:00,20:00')"],
        ["startDate / endDate", "TEXT NOT NULL", "ISO8601 course start and end timestamps"],
        ["isActive", "INTEGER (1/0)", "1 for active/scheduled; 0 for paused"],
        ["imagePath", "TEXT NULLABLE", "Relative file path in app documents dir"],
        ["createdAt", "TEXT NOT NULL", "ISO8601 record creation timestamp"],
    ]
    table(doc, ["Column Name", "SQLite Type & Constraint", "Description & Clinical Purpose"], med_cols, [1.4, 1.4, 4.07], font_size=7.0, space_after=2)

    para(doc, "Table 7.2: SQLite Table 'history' (Intake Compliance Logs)", bold_prefix="Schema Definition: ")
    hist_cols = [
        ["id", "TEXT (PK)", "Composite ID: '<medId>_<dateStr>_<timeStr>' guaranteeing uniqueness."],
        ["medicineId", "TEXT NOT NULL, FK", "Foreign Key referencing medicines(id) ON DELETE CASCADE."],
        ["medicineName / dosage", "TEXT NOT NULL", "Denormalized name and dosage strings for fast reporting query performance."],
        ["scheduledTime / actualTime", "TEXT NOT NULL / NULL", "Scheduled time 'HH:mm' and actual user intake ISO8601 timestamp."],
        ["status", "TEXT NOT NULL", "Intake status enum: 'pending', 'taken', 'skipped', 'missed'."],
        ["date", "TEXT NOT NULL", "Scheduled intake date string formatted as 'yyyy-MM-dd'."],
    ]
    table(doc, ["Column Name", "SQLite Type & Constraint", "Description & Operational Purpose"], hist_cols, [1.4, 1.4, 4.07], font_size=7.0, space_after=2)

    doc.add_page_break()

    # =========================================================================
    # PAGE 13: SECTION 8 & 9 — SYSTEM ARCHITECTURE & BUSINESS RULES
    # =========================================================================
    h1(doc, "8. System Architecture Breakdown")
    para(doc, "The object-oriented design and runtime physical component topology isolate presentation from domain models, local SQLite services, and planned backend APIs.")

    figure(doc, "fig12_class.png", "11", "Object-Oriented Domain Class Diagram", width_inches=4.1, space_after=2)
    figure(doc, "fig17_component.png", "12", "Component & Subsystem Architecture Diagram", width_inches=4.1, space_after=2)

    h1(doc, "9. Business Rules and Clinical Constraints")
    br_data = [
        ["BR-01", "Mandatory Identification", "Every medication record must possess a non-empty Name and non-empty Dosage before saving."],
        ["BR-02", "Chronological Integrity", "Course End Date must be >= Start Date. Advancing Start Date past End Date auto-advances End Date."],
        ["BR-03", "Reminder Interval Rule", "An active medicine must define at least one valid 24-hour reminder time slot formatted as 'HH:mm'."],
        ["BR-04", "Cascade Deletion Rule", "Deleting a medicine must purge all scheduled alarms, delete associated photos, and cascade delete intake logs."],
        ["BR-05", "Automatic Missed Status", "Any pending daily dose whose scheduled time has elapsed without user logging transitions to 'missed' status."],
        ["BR-06", "Offline Autonomy Directive", "Core CRUD, exact alarm scheduling, dose logging, and catalogue search must function 100% offline."],
        ["BR-07", "Prescription Non-Invention", "OCR scanner must never guess clinical schedules; ambiguous text must flag as 'Needs confirmation'."],
    ]
    table(doc, ["Rule ID", "Business Rule Title", "Compliance Constraint & Operational Enforcement"], br_data, [0.7, 1.6, 4.57], font_size=7.2, space_after=2)

    doc.add_page_break()

    # =========================================================================
    # PAGE 14: SECTION 10, 11 & 12 — ERROR HANDLING, SECURITY & TRACEABILITY
    # =========================================================================
    h1(doc, "10. Error Handling and Exceptional Conditions")
    err_data = [
        ["Database Collisions / Upgrades", "StorageService executes schema migrations within try-catch blocks using defensive ALTER TABLE statements to prevent crashes."],
        ["Alarm Permission Rejection", "If SCHEDULE_EXACT_ALARM is denied, NotificationService logs the exception silently, saving database records safely."],
        ["Hardware Camera Unavailable", "If camera hardware is missing or permission is denied, SmartScannerScreen catches platform errors and presents Gallery fallback."],
        ["Unreadable / Blurry OCR Image", "When text is illegible, ScannerService returns MatchConfidence.uncertain, directing user to manual form editing."],
        ["Backend Server Unreachable", "If planned PHP API connection fails, ScannerService falls back immediately to client-side catalogue parsing."],
    ]
    table(doc, ["Exceptional Condition", "Mitigation Strategy & System Behavior"], err_data, [1.8, 5.07], font_size=7.2, space_after=2)

    h1(doc, "11. Security, Privacy, and Data Protection")
    para(doc, "1. Sandboxed Local Storage: SQLite database files and medicine photos reside in private internal sandbox directories (/data/user/0/<pkg>/app_flutter).\n2. Medical Data Privacy: Zero third-party ad trackers or unauthorized analytics. Photos remain local unless explicitly synced by the user.\n3. Server API Key Isolation: Server-side vision API keys (OCR_SERVICE_API_KEY) are stored in server environment variables, never in Flutter code.\n4. Danger Zone Operations: Settings screen provides two-stage confirmation dialogues for 'Clear History' and 'Clear All Data' (factory reset).")

    h1(doc, "12. Requirements Traceability Matrix (RTM)")
    rtm_data = [
        ["FR-01", "Registration", "UC-02", "lib/screens/auth/register_screen.dart", "TC-01"],
        ["FR-02", "Login", "UC-01", "lib/screens/auth/login_screen.dart", "TC-02"],
        ["FR-03", "Logout", "UC-01", "lib/screens/settings/settings_screen.dart", "TC-03"],
        ["FR-06", "Add Medicine", "UC-03", "lib/screens/medicines/add_edit_medicine_screen.dart", "TC-04"],
        ["FR-07", "Edit Medicine", "UC-04", "lib/screens/medicines/add_edit_medicine_screen.dart", "TC-05"],
        ["FR-08", "View Details", "UC-04", "lib/screens/medicines/medicine_details_screen.dart", "TC-06"],
        ["FR-09", "Delete Medicine", "UC-05", "lib/services/storage_service.dart", "TC-07"],
        ["FR-10", "Toggle Status", "UC-04", "lib/repositories/medicine_repository.dart", "TC-06"],
        ["FR-11", "Search & Filter", "UC-03", "lib/screens/medicines/medicines_screen.dart", "TC-05"],
        ["FR-12", "Drug Catalogue", "UC-03", "lib/services/medicine_recommendation_service.dart", "TC-14"],
        ["FR-13", "Reminder Alarms", "UC-06", "lib/services/notification_service.dart", "TC-08"],
        ["FR-14", "Intake Logging", "UC-07", "lib/screens/home/home_screen.dart", "TC-09"],
        ["FR-15", "History Review", "UC-08", "lib/screens/history/history_screen.dart", "TC-11"],
        ["FR-16", "Photo Attachments", "UC-03", "lib/widgets/app_image_widget.dart", "TC-10"],
        ["FR-17", "Package Scanner", "UC-09", "lib/screens/scanner/smart_scanner_screen.dart", "TC-12"],
        ["FR-18", "Prescription Scan", "UC-10", "lib/screens/scanner/scanner_review_screen.dart", "TC-13"],
        ["FR-19", "Themes & Sounds", "UC-11", "lib/core/theme/app_theme.dart", "TC-15"],
        ["FR-20", "Family Caregiver", "UC-12", "backend/database/schema.sql (Proposed)", "TC-15"],
    ]
    table(doc, ["Req ID", "Feature Name", "Use Case", "Source Implementation Files", "Test Case"], rtm_data, [0.6, 1.2, 0.7, 3.67, 0.7], font_size=7.0, space_after=2)

    doc.add_page_break()

    # =========================================================================
    # PAGE 15: SECTION 13 & 14 — QA ACCEPTANCE TESTING & ROADMAP
    # =========================================================================
    h1(doc, "13. Acceptance Criteria and Testing Overview")
    para(doc, "Verification adheres to a four-tiered testing hierarchy: Unit Tests (Dart test), Integration Tests (sqflite_common_ffi), UI Component Tests, and Manual Acceptance Verifications.")

    tc_data = [
        ["TC-01", "Registration Validation", "Submit empty name and short password", "Validation errors displayed; submission blocked", "PASS"],
        ["TC-02", "Valid Login Flow", "Input valid email and registered password", "Navigates to MainShell; session persisted in prefs", "PASS"],
        ["TC-03", "Session Logout", "Tap Logout button in Settings Screen", "Preferences cleared; returns to Login Screen", "PASS"],
        ["TC-04", "Single Medicine Addition", "Enter 'Dolo 650', 650mg, Once daily, 08:00", "Record inserted in SQLite; 1 alarm registered", "PASS"],
        ["TC-05", "Multi-Card Creation", "Add 2 medicine cards in AddEdit and save", "Both medicines inserted in SQLite database", "PASS"],
        ["TC-06", "Toggle Medicine Active", "Switch active to paused in medicine details", "Status updated; alarm slots cancelled", "PASS"],
        ["TC-07", "Cascade Delete Test", "Delete medicine with 5 history log entries", "Medicine and all 5 history records purged", "PASS"],
        ["TC-08", "Exact Alarm Trigger", "Schedule reminder for current time + 1 min", "Notification banner sounds at exact minute", "PASS"],
        ["TC-09", "Log Dose 'TAKE'", "Tap 'TAKE' button on Home dashboard card", "Status set to taken; actualTime logged; ring updates", "PASS"],
        ["TC-10", "Photo Attachment", "Capture photo from Camera and save medicine", "Photo saved to app docs dir; thumbnail renders", "PASS"],
        ["TC-11", "History Multi-Filter", "Filter history by 'Skipped' and date range", "List displays only matching skipped logs", "PASS"],
        ["TC-12", "Package OCR Recognition", "Scan packaging with text 'DOLO 650 mg'", "Auto-extracts name 'Dolo 650' and dosage '650 mg'", "PASS"],
        ["TC-13", "Prescription Parsing", "Scan prescription with 'Tab. Amox 500mg BD'", "Recognizes Amoxicillin, 500mg, Twice a day", "PASS"],
        ["TC-14", "Catalogue Autocomplete", "Type 'Amox' in medicine name field", "Suggestions display 'Amoxicillin' and 'Amoxil'", "PASS"],
        ["TC-15", "Dark Theme Switch", "Select 'Dark' theme radio in Settings", "App re-renders instantly with dark color palette", "PASS"],
    ]
    table(doc, ["Test ID", "Test Scenario", "Execution Steps", "Expected Result", "Status"], tc_data, [0.6, 1.4, 1.9, 2.37, 0.6], font_size=7.0, space_after=3)

    h1(doc, "14. Limitations and Future Architectural Roadmap")
    para(doc, "• 14.1 Current Implementation Baseline: Complete local SQLite medicine CRUD with cascade foreign keys, dynamic multi-medicine card creation, timezone-aware exact alarms, daily dose progress ring, compliance history filtering, photo attachments with Web BLOB support, 700+ drug catalogue autocomplete, client OCR regex/catalogue parser with review editing, Light and Dark themes, and local session management.")
    para(doc, "• 14.2 Documented In-Progress REST APIs: Social OAuth (Google, Facebook, X) and SMS OTP interfaces display configuration specifications. PHP backend endpoints (bulk-create.php, extract-package.php, extract-prescription.php) and MySQL schema are authored but require live server hosting.")
    para(doc, "• 14.3 Future Roadmap: Multi-device cloud sync with conflict-free timestamp resolution; caregiver push notification escalation for elderly patients; Cloud Vision AI for cursive handwriting; drug-drug interaction alerts; and PDF compliance exports for doctors.")

    doc.add_page_break()

    # =========================================================================
    # PAGE 16: SECTION 15 — APPENDICES & FORMAL ACADEMIC SIGN-OFF
    # =========================================================================
    h1(doc, "15. Appendices")
    h2(doc, "Appendix A: Glossary of Medical and Technical Terms")
    app_a = [
        ["Adherence", "The extent to which a patient takes medications as prescribed by their healthcare provider."],
        ["Bioavailability", "The rate and extent to which the active drug substance is absorbed and becomes available at site of action."],
        ["Dosage Form", "The physical form of a pharmaceutical product (e.g. tablet, capsule, suspension, injection, drops)."],
        ["Generic Name", "The official non-proprietary chemical name of a drug ingredient (e.g. Paracetamol is generic for Dolo)."],
        ["PRAGMA foreign_keys", "SQLite command required to enable referential integrity and ON DELETE CASCADE constraints."],
        ["BroadcastReceiver", "Android component that receives system broadcast intents, such as device boot completion."],
    ]
    table(doc, ["Term", "Technical & Clinical Definition"], app_a, [1.6, 5.27], font_size=7.2, space_after=3)

    h2(doc, "Appendix B: Technical Implementation Notes")
    para(doc, "1. SQLite Version 3 Migration: Handled in StorageService via databaseVersion constant. Upgrades incrementally apply ALTER TABLE statements (adding imagePath in v2 and medicine_images BLOB in v3) within try-catch blocks to prevent database corruption.")
    para(doc, "2. Deterministic Alarm Cancellation: Notification IDs are derived via (medicineId.hashCode + index) & 0x7FFFFFFF. Deleting or editing a medicine deterministically loops through indices 0 to 9, guaranteeing that all registered alarms are cancelled without extra tracking tables.")
    para(doc, "3. Cross-Platform Image Abstraction: The AppImage domain model encapsulates both File paths (native mobile) and Uint8List memory bytes (web), decoupling UI widgets from operating system file storage implementations.")

    h1(doc, "Academic Project Sign-Off and Approval")
    para(doc, "This Software Requirements Specification document has been reviewed and approved as meeting the requirements of the Cross-Platform Mobile Application Development (CPMAD) curriculum for the academic year 2025–2026.", space_after=6)

    sign_table = doc.add_table(rows=2, cols=3)
    sign_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    set_table_borders(sign_table, color="CCCCCC")
    sign_headers = ["Student / Candidate", "Project Guide / Supervisor", "Head of Department"]
    sign_data = [
        "Prem Jethva\nEnrollment: 92510133019\nSignature: ______________\nDate: October 2026",
        "Faculty Advisor\nDepartment of CE / CA\nSignature: ______________\nDate: October 2026",
        "Head of Department\nFaculty of Tech & CA\nSignature: ______________\nDate: October 2026",
    ]
    for i in range(3):
        c_hdr = sign_table.rows[0].cells[i]
        c_hdr.text = sign_headers[i]
        c_hdr.width = Inches(2.29)
        set_cell_background(c_hdr, "F4F6F9")
        set_cell_margins(c_hdr, top=50, bottom=50, left=70, right=70)
        c_hdr.paragraphs[0].runs[0].font.name = "Calibri"
        c_hdr.paragraphs[0].runs[0].font.size = Pt(8.5)
        c_hdr.paragraphs[0].runs[0].font.bold = True
        c_hdr.paragraphs[0].runs[0].font.color.rgb = RGBColor(31, 73, 125)

        c_val = sign_table.rows[1].cells[i]
        c_val.text = sign_data[i]
        c_val.width = Inches(2.29)
        set_cell_background(c_val, "FFFFFF")
        set_cell_margins(c_val, top=60, bottom=60, left=70, right=70)
        p = c_val.paragraphs[0]
        p.paragraph_format.line_spacing = 1.15
        for r in p.runs:
            r.font.name = "Calibri"
            r.font.size = Pt(8.0)
            r.font.color.rgb = RGBColor(40, 40, 40)

    # =========================================================================
    # SAVE AND EXPORT
    # =========================================================================
    output_dir = r"D:\MU\CPMAD\Project"
    os.makedirs(output_dir, exist_ok=True)
    docx_path = os.path.join(output_dir, "Medicine_Reminder_App_SRS.docx")
    pdf_path = os.path.join(output_dir, "Medicine_Reminder_App_SRS.pdf")

    print(f"Saving DOCX to: {docx_path}")
    doc.save(docx_path)
    print("DOCX successfully saved.")

    print("Converting DOCX to PDF via Word COM ExportAsFixedFormat...")
    word = None
    doc_com = None
    try:
        import win32com.client
        word = win32com.client.Dispatch("Word.Application")
        word.Visible = False
        doc_com = word.Documents.Open(os.path.abspath(docx_path))
        try:
            # 17 = wdExportFormatPDF
            doc_com.ExportAsFixedFormat(os.path.abspath(pdf_path), 17)
            print(f"PDF successfully generated via ExportAsFixedFormat: {pdf_path}")
        except Exception as exp_err:
            print(f"ExportAsFixedFormat failed ({exp_err}), trying SaveAs...")
            doc_com.SaveAs(os.path.abspath(pdf_path), FileFormat=17)
            print(f"PDF successfully generated via SaveAs: {pdf_path}")
    except Exception as e:
        print(f"Error generating PDF: {e}")
        try:
            from docx2pdf import convert
            convert(docx_path, pdf_path)
            print(f"PDF generated via docx2pdf fallback: {pdf_path}")
        except Exception as d2p_err:
            print(f"docx2pdf also failed: {d2p_err}")
    finally:
        if doc_com is not None:
            try:
                doc_com.Close(False)
            except Exception:
                pass
        if word is not None:
            try:
                word.Quit()
            except Exception:
                pass

    # Verify page count with pypdf
    try:
        import pypdf
        reader = pypdf.PdfReader(pdf_path)
        print(f"\n>>> FINAL VERIFIED PDF PAGE COUNT: {len(reader.pages)} PAGES <<<")
    except Exception as pdf_err:
        print(f"Could not verify page count: {pdf_err}")

    print("SRS Generation Finished Successfully!")

if __name__ == "__main__":
    build_16page_srs()
