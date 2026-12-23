import os
from datetime import datetime
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import qn, nsdecls

ROOT = os.path.dirname(os.path.abspath(__file__))
DIAGRAMS = os.path.join(ROOT, 'scratch_diagrams')
LOGO_PATH = os.path.join(ROOT, 'assets', 'images', 'logo.jpg')
OUT_PATH = os.path.join(ROOT, 'project_documentation', 'Medicine_Reminder_SRS_Complete.docx')

# Brand colors matching AppTheme
HEX_PRIMARY = 'B85C38'
HEX_PRIMARY_DARK = '8E4224'
HEX_CHARCOAL = '292521'
HEX_MUTED = '756E66'
HEX_SAND = 'F6F1E8'
HEX_ALT_ROW = 'FAF7F2'
HEX_BORDER = 'E0D4C3'
HEX_CALLOUT_BG = 'FDF6F0'

RGB_PRIMARY = RGBColor(0xB8, 0x5C, 0x38)
RGB_CHARCOAL = RGBColor(0x29, 0x25, 0x21)
RGB_MUTED = RGBColor(0x75, 0x6E, 0x66)
RGB_WHITE = RGBColor(0xFF, 0xFF, 0xFF)


def set_cell_shading(cell, color_hex):
    shading = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{color_hex}"/>')
    cell._tc.get_or_add_tcPr().append(shading)


def set_cell_margins(cell, top=80, bottom=80, left=120, right=120):
    tcPr = cell._tc.get_or_add_tcPr()
    tcMar = OxmlElement('w:tcMar')
    for m, val in (('top', top), ('bottom', bottom), ('left', left), ('right', right)):
        node = OxmlElement(f'w:{m}')
        node.set(qn('w:w'), str(val))
        node.set(qn('w:type'), 'dxa')
        tcMar.append(node)
    tcPr.append(tcMar)


def set_table_borders(table, color=HEX_BORDER, sz='4'):
    tblPr = table._tbl.tblPr
    borders = parse_xml(
        f'<w:tblBorders {nsdecls("w")}>'
        f'  <w:top w:val="single" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'  <w:bottom w:val="single" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'  <w:left w:val="single" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'  <w:right w:val="single" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'  <w:insideH w:val="single" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'  <w:insideV w:val="single" w:sz="{sz}" w:space="0" w:color="{color}"/>'
        f'</w:tblBorders>'
    )
    tblPr.append(borders)


def add_page_number_field(paragraph):
    run = paragraph.add_run('Page ')
    run.font.size = Pt(8.5)
    run.font.color.rgb = RGB_MUTED

    fld = parse_xml(
        f'<w:fldSimple {nsdecls("w")} w:instr="PAGE">'
        f'  <w:r><w:rPr><w:sz w:val="17"/><w:color w:val="{HEX_MUTED}"/></w:rPr><w:t>1</w:t></w:r>'
        f'</w:fldSimple>'
    )
    paragraph._p.append(fld)

    run2 = paragraph.add_run(' of ')
    run2.font.size = Pt(8.5)
    run2.font.color.rgb = RGB_MUTED

    fld2 = parse_xml(
        f'<w:fldSimple {nsdecls("w")} w:instr="NUMPAGES">'
        f'  <w:r><w:rPr><w:sz w:val="17"/><w:color w:val="{HEX_MUTED}"/></w:rPr><w:t>1</w:t></w:r>'
        f'</w:fldSimple>'
    )
    paragraph._p.append(fld2)


def add_bottom_border(paragraph, color=HEX_PRIMARY, sz='12'):
    pPr = paragraph._p.get_or_add_pPr()
    pBdr = parse_xml(
        f'<w:pBdr {nsdecls("w")}>'
        f'  <w:bottom w:val="single" w:sz="{sz}" w:space="4" w:color="{color}"/>'
        f'</w:pBdr>'
    )
    pPr.append(pBdr)


def setup_styles(doc):
    normal = doc.styles['Normal']
    normal.font.name = 'Calibri'
    normal.font.size = Pt(10)
    normal.font.color.rgb = RGB_CHARCOAL
    normal.paragraph_format.space_after = Pt(4.5)
    normal.paragraph_format.line_spacing = 1.15


def add_h1(doc, text):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(14)
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.keep_with_next = True
    r = p.add_run(text)
    r.font.name = 'Calibri'
    r.font.size = Pt(16)
    r.font.bold = True
    r.font.color.rgb = RGB_PRIMARY
    add_bottom_border(p, HEX_PRIMARY, '12')
    return p


def add_h2(doc, text):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(10)
    p.paragraph_format.space_after = Pt(4)
    p.paragraph_format.keep_with_next = True
    r = p.add_run(text)
    r.font.name = 'Calibri'
    r.font.size = Pt(12.5)
    r.font.bold = True
    r.font.color.rgb = RGB_CHARCOAL
    return p


def add_h3(doc, text):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(7)
    p.paragraph_format.space_after = Pt(2)
    p.paragraph_format.keep_with_next = True
    r = p.add_run(text)
    r.font.name = 'Calibri'
    r.font.size = Pt(10.8)
    r.font.bold = True
    r.font.color.rgb = RGBColor(0x8E, 0x42, 0x24)
    return p


def add_body(doc, text, bold_prefix=None):
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(4.5)
    p.paragraph_format.line_spacing = 1.15
    if bold_prefix:
        rb = p.add_run(bold_prefix)
        rb.font.bold = True
        rb.font.size = Pt(10)
        rb.font.color.rgb = RGB_CHARCOAL
    r = p.add_run(text)
    r.font.size = Pt(10)
    r.font.color.rgb = RGB_CHARCOAL
    return p


def add_bullet(doc, text, bold_prefix=None):
    p = doc.add_paragraph(style='List Bullet')
    p.paragraph_format.space_after = Pt(2.5)
    p.paragraph_format.line_spacing = 1.12
    if bold_prefix:
        rb = p.add_run(bold_prefix)
        rb.font.bold = True
        rb.font.size = Pt(9.5)
        rb.font.color.rgb = RGB_CHARCOAL
    r = p.add_run(text)
    r.font.size = Pt(9.5)
    r.font.color.rgb = RGB_CHARCOAL
    return p


def add_callout(doc, title, text, accent=HEX_PRIMARY, bg=HEX_CALLOUT_BG):
    tbl = doc.add_table(rows=1, cols=1)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell = tbl.cell(0, 0)
    set_cell_shading(cell, bg)
    set_cell_margins(cell, top=110, bottom=110, left=160, right=140)
    tcPr = cell._tc.get_or_add_tcPr()
    borders = parse_xml(
        f'<w:tcBorders {nsdecls("w")}>'
        f'  <w:left w:val="single" w:sz="24" w:space="0" w:color="{accent}"/>'
        f'  <w:top w:val="single" w:sz="4" w:space="0" w:color="{HEX_BORDER}"/>'
        f'  <w:right w:val="single" w:sz="4" w:space="0" w:color="{HEX_BORDER}"/>'
        f'  <w:bottom w:val="single" w:sz="4" w:space="0" w:color="{HEX_BORDER}"/>'
        f'</w:tcBorders>'
    )
    tcPr.append(borders)
    p = cell.paragraphs[0]
    p.paragraph_format.space_after = Pt(2)
    rt = p.add_run(title + ': ')
    rt.font.bold = True
    rt.font.size = Pt(9.5)
    rt.font.color.rgb = RGB_PRIMARY if accent == HEX_PRIMARY else RGB_CHARCOAL
    rb = p.add_run(text)
    rb.font.size = Pt(9.2)
    rb.font.color.rgb = RGB_CHARCOAL
    sp = doc.add_paragraph()
    sp.paragraph_format.space_after = Pt(3)


def add_styled_table(doc, headers, rows, col_widths=None, font_size=8.6, header_color=HEX_PRIMARY):
    tbl = doc.add_table(rows=1 + len(rows), cols=len(headers))
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    tbl.autofit = False
    set_table_borders(tbl, HEX_BORDER, '4')

    # Header row
    hdr_row = tbl.rows[0]
    trPr = hdr_row._tr.get_or_add_trPr()
    trPr.append(parse_xml(f'<w:tblHeader {nsdecls("w")}/>'))
    trPr.append(parse_xml(f'<w:cantSplit {nsdecls("w")}/>'))

    for j, h in enumerate(headers):
        cell = hdr_row.cells[j]
        set_cell_shading(cell, header_color)
        set_cell_margins(cell, top=90, bottom=90, left=100, right=100)
        cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
        p = cell.paragraphs[0]
        p.paragraph_format.space_after = Pt(0)
        r = p.add_run(h)
        r.font.bold = True
        r.font.size = Pt(font_size)
        r.font.color.rgb = RGB_WHITE

    # Data rows
    for i, row_data in enumerate(rows):
        row = tbl.rows[i + 1]
        row._tr.get_or_add_trPr().append(parse_xml(f'<w:cantSplit {nsdecls("w")}/>'))
        bg = HEX_ALT_ROW if i % 2 == 1 else 'FFFFFF'
        for j, val in enumerate(row_data):
            cell = row.cells[j]
            set_cell_shading(cell, bg)
            set_cell_margins(cell, top=65, bottom=65, left=100, right=100)
            cell.vertical_alignment = WD_ALIGN_VERTICAL.TOP
            p = cell.paragraphs[0]
            p.paragraph_format.space_after = Pt(0)
            p.paragraph_format.line_spacing = 1.08
            r = p.add_run(str(val))
            r.font.size = Pt(font_size)
            if j == 0 and len(str(val)) <= 12:
                r.font.bold = True
                r.font.color.rgb = RGBColor(0x8E, 0x42, 0x24)
            else:
                r.font.color.rgb = RGB_CHARCOAL

    if col_widths:
        tblPr = tbl._tbl.tblPr
        tblLayout = parse_xml(f'<w:tblLayout {nsdecls("w")} w:type="fixed"/>')
        tblPr.append(tblLayout)
        total_w = int(sum(col_widths) * 1440)
        tblW = parse_xml(f'<w:tblW {nsdecls("w")} w:w="{total_w}" w:type="dxa"/>')
        tblPr.append(tblW)
        tblGrid = tbl._tbl.tblGrid
        if tblGrid is not None:
            for child in list(tblGrid):
                tblGrid.remove(child)
            for w in col_widths:
                tblGrid.append(parse_xml(f'<w:gridCol {nsdecls("w")} w:w="{int(w * 1440)}"/>'))
        for row in tbl.rows:
            for j, w in enumerate(col_widths):
                tcPr = row.cells[j]._tc.get_or_add_tcPr()
                for old in tcPr.findall(qn('w:tcW')):
                    tcPr.remove(old)
                tcPr.append(parse_xml(f'<w:tcW {nsdecls("w")} w:w="{int(w * 1440)}" w:type="dxa"/>'))

    sp = doc.add_paragraph()
    sp.paragraph_format.space_after = Pt(4)
    return tbl


def add_figure(doc, filename, caption, width_in=6.45):
    path = os.path.join(DIAGRAMS, filename)
    if not os.path.exists(path):
        add_body(doc, f'[Diagram missing: {filename}]')
        return
    p_img = doc.add_paragraph()
    p_img.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_img.paragraph_format.space_before = Pt(6)
    p_img.paragraph_format.space_after = Pt(2)
    p_img.paragraph_format.keep_with_next = True
    p_img.add_run().add_picture(path, width=Inches(width_in))

    p_cap = doc.add_paragraph()
    p_cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_cap.paragraph_format.space_after = Pt(8)
    rc = p_cap.add_run(caption)
    rc.font.italic = True
    rc.font.size = Pt(8.8)
    rc.font.color.rgb = RGB_MUTED


def configure_headers_footers(doc):
    section = doc.sections[0]
    section.different_first_page_header_footer = True
    section.page_width = Inches(8.5)
    section.page_height = Inches(11.0)
    section.top_margin = Inches(0.72)
    section.bottom_margin = Inches(0.68)
    section.left_margin = Inches(0.72)
    section.right_margin = Inches(0.72)

    hdr = section.header
    hp = hdr.paragraphs[0]
    hp.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    hr = hp.add_run('Medicine Reminder App  |  Software Requirements Specification (v2.0)')
    hr.font.size = Pt(8.2)
    hr.font.color.rgb = RGB_MUTED
    add_bottom_border(hp, HEX_BORDER, '6')

    ftr = section.footer
    fp = ftr.paragraphs[0]
    fp.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    add_page_number_field(fp)


def build_cover_page(doc):
    # Top accent bar
    bar = doc.add_table(rows=1, cols=1)
    bar.alignment = WD_TABLE_ALIGNMENT.CENTER
    c = bar.cell(0, 0)
    set_cell_shading(c, HEX_PRIMARY)
    set_cell_margins(c, top=80, bottom=80, left=100, right=100)
    bp = c.paragraphs[0]
    bp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    br = bp.add_run('IEEE Std 830-1998  /  ISO/IEC/IEEE 29148 COMPLIANT SPECIFICATION')
    br.font.size = Pt(9)
    br.font.bold = True
    br.font.color.rgb = RGB_WHITE

    sp = doc.add_paragraph()
    sp.paragraph_format.space_before = Pt(34)

    if os.path.exists(LOGO_PATH):
        lp = doc.add_paragraph()
        lp.alignment = WD_ALIGN_PARAGRAPH.CENTER
        lp.add_run().add_picture(LOGO_PATH, width=Inches(1.35))

    p_tag = doc.add_paragraph()
    p_tag.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_tag.paragraph_format.space_before = Pt(12)
    rt = p_tag.add_run('SOFTWARE REQUIREMENTS SPECIFICATION (SRS)')
    rt.font.size = Pt(13)
    rt.font.bold = True
    rt.font.color.rgb = RGB_PRIMARY

    p_title = doc.add_paragraph()
    p_title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_title.paragraph_format.space_before = Pt(8)
    p_title.paragraph_format.space_after = Pt(6)
    rt2 = p_title.add_run('Medicine Reminder App')
    rt2.font.size = Pt(32)
    rt2.font.bold = True
    rt2.font.color.rgb = RGB_CHARCOAL

    p_sub = doc.add_paragraph()
    p_sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_sub.paragraph_format.space_after = Pt(28)
    rs = p_sub.add_run(
        'Cross-Platform Medication Adherence, Native Alarm Scheduling,\n'
        'Multi-Provider OTP Authentication, On-Device ML Kit Prescription OCR,\n'
        'and Full-Stack PHP 8 / MySQL 8 Backend Specification'
    )
    rs.font.size = Pt(11.5)
    rs.font.color.rgb = RGB_MUTED

    # Metadata block
    meta_rows = [
        ['Document ID', 'MED-REM-SRS-002'],
        ['Document Version', '2.0 (Complete Frontend, Native Android & Backend Release)'],
        ['Application Version', '1.0.0+1 (Android Debug & Play Store Pre-Launch Spec)'],
        ['Android Package ID', 'com.example.medicine_reminder_app'],
        ['Frontend Stack', 'Flutter (Dart SDK ^3.12.2), Material 3, Provider 6.1.5+1'],
        ['Native & Cloud Services', 'Kotlin MethodChannel, Firebase Project e-com-e41a4, Google ML Kit OCR'],
        ['Backend Stack', 'PHP 8.x REST API (PDO), MySQL 8.0+ / MariaDB 10.4+ (8 Tables)'],
        ['Local Database', 'SQLite v4 (sqflite 2.4.3) with Strict Per-User Data Isolation'],
        ['Verification Status', 'flutter analyze: 0 Issues | flutter test: 23/23 Passed'],
        ['Tested Physical Devices', 'CPH2381 (Android 14 / API 34), motorola edge 60 fusion (Android 17 / API 37)'],
        ['Date Prepared', datetime.now().strftime('%d %B %Y')],
    ]
    add_styled_table(doc, ['Attribute', 'Specification Detail'], meta_rows, col_widths=[2.25, 4.75], font_size=9.2)

    p_note = doc.add_paragraph()
    p_note.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_note.paragraph_format.space_before = Pt(28)
    rn = p_note.add_run('Prepared for Academic Submission (CPMAD — Marwadi University) & Google Play Store Launch Readiness')
    rn.font.size = Pt(9.2)
    rn.font.italic = True
    rn.font.color.rgb = RGB_MUTED

    doc.add_page_break()


def build_toc_and_revisions(doc):
    add_h1(doc, 'Table of Contents')
    toc_rows = [
        ['1', 'Introduction', 'Purpose, Scope, Audience, Acronyms, Overview, References'],
        ['2', 'Overall Description', 'Context Diagram, Architecture, User Classes, Constraints, Dependencies'],
        ['3', 'System Architecture (Full Stack)', 'Frontend (40 Dart Files), Native Android, PHP Backend, Dual Database'],
        ['4', 'External Interface Requirements', 'UI Screens, Hardware, Software, Firebase, SMTP, SMS & REST Interfaces'],
        ['5', 'Functional Requirements (FR-01 – FR-42)', 'Auth/OTP, Dashboard, CRUD, Alarms, ML Kit OCR, History, Settings, APIs'],
        ['6', 'Backend & REST API Specification', 'All 12 PHP Endpoints, db.php Helpers, Auth Flow, Environment Variables'],
        ['7', 'Database Schema Specification', 'SQLite v4 Local Schema (3 Tables) & MySQL Server Schema (8 Tables)'],
        ['8', 'Non-Functional Requirements (NFR)', 'Performance, Reliability, Security, Privacy, Usability, Play Store Compliance'],
        ['9', 'Verification, Testing & QA Matrix', '23 Automated Tests, Device Testing Logs, Play Store Pre-Launch Checklist'],
        ['10', 'Requirements Traceability Matrix', 'Mapping FR IDs to Frontend, Backend, Database & Test Artifacts'],
        ['11', 'Appendices', 'A: Clinical Abbreviations | B: Android Permissions | C: Dependency Versions'],
    ]
    add_styled_table(doc, ['Section', 'Title', 'Key Contents'], toc_rows, col_widths=[0.65, 2.55, 3.80], font_size=8.8)

    add_h2(doc, 'Document Revision History')
    rev_rows = [
        ['1.0', 'Initial Draft', 'Project Team', 'Baseline Flutter UI, SQLite v3, placeholder auth notices, mock OCR scanner'],
        ['2.0', datetime.now().strftime('%d %b %Y'), 'Project Team', 'Full working Auth + mandatory OTP (Gmail SMTP & Firebase Phone Auth + Fast2SMS/MSG91/Twilio/PHP), real Android Google account picker, SQLite v4 per-user isolation, native looping full-screen alarm & stop-on-taken, Google ML Kit OCR with strict validation & fuzzy matching, 12 PHP backend APIs, 8 MySQL tables, 23 passing automated tests'],
    ]
    add_styled_table(doc, ['Version', 'Date', 'Author', 'Summary of Changes'], rev_rows, col_widths=[0.65, 1.05, 1.10, 4.20], font_size=8.5)
    doc.add_page_break()


def build_section_1(doc):
    add_h1(doc, '1. Introduction')

    add_h2(doc, '1.1 Purpose')
    add_body(
        doc,
        'This Software Requirements Specification (SRS) defines the complete functional, architectural, database, API, security, '
        'and non-functional requirements for the Medicine Reminder App (Version 2.0). It serves as the authoritative technical '
        'reference covering both the client-side application (Flutter frontend + native Android Kotlin layer) and the server-side '
        'backend (PHP 8 REST APIs + MySQL 8 database + Firebase Phone Auth + external SMTP/SMS OTP providers).'
    )

    add_h2(doc, '1.2 Scope')
    add_body(
        doc,
        'The Medicine Reminder App is an offline-first, multi-user medication tracking and alarm application targeting Android '
        '(primary), iOS, and Web browsers. The system enables patients and caregivers to:'
    )
    add_bullet(doc, 'Authenticate securely with per-user isolated data using Email/Password, Registration, native Android Google Account Picker, Facebook, X, or Mobile Phone Number — protected by mandatory 6-digit OTP verification (Gmail SMTP, Firebase Phone Auth, or Fast2SMS / MSG91 / Twilio / PHP SMS).')
    add_bullet(doc, 'Manage full medication schedules (single or bulk multi-medicine add, edit, pause/resume, delete, medicine photo attachment, instructions, quantity tracking, and smart brand/generic autocomplete suggestions).')
    add_bullet(doc, 'Receive reliable, looping full-screen phone alarms (AlarmManager + native MediaPlayer on STREAM_ALARM + vibration + FLAG_INSISTENT) with instant stop-on-Taken, Snooze 10m (including background isolate), and reboot recovery.')
    add_bullet(doc, 'Scan medicine packages and doctor prescriptions using real on-device Google ML Kit OCR with strict validation that rejects random non-medical photos and fuzzy matching that recovers from OCR typos.')
    add_bullet(doc, 'Track daily adherence progress, inspect filterable intake history (by medicine, status, and date range), and optionally connect to a production PHP 8 + MySQL 8 backend.')

    add_h2(doc, '1.3 Intended Audience')
    add_bullet(doc, 'Developers & Maintainers: ', bold_prefix='• ') if False else None
    add_styled_table(
        doc,
        ['Audience', 'How This SRS Is Used'],
        [
            ['Developers (Flutter / Android / PHP)', 'Implementing features, API contracts, database migrations, and maintaining code quality'],
            ['QA & Testers', 'Executing unit, widget, device-level alarm, OCR validation, and multi-user isolation tests'],
            ['Project Evaluators / Faculty', 'Reviewing IEEE-compliant design, traceability, architecture, and verification evidence'],
            ['Product Owner / Play Store Release Lead', 'Validating security readiness, permissions, Data Safety compliance, and launch checklist'],
        ],
        col_widths=[2.40, 4.60], font_size=8.7
    )

    add_h2(doc, '1.4 Definitions, Acronyms, and Abbreviations')
    add_styled_table(
        doc,
        ['Term / Acronym', 'Definition'],
        [
            ['SRS', 'Software Requirements Specification (IEEE Std 830-1998 / ISO/IEC/IEEE 29148)'],
            ['OTP', 'One-Time Password — time-limited 6-digit verification code (5-minute expiry)'],
            ['OCR', 'Optical Character Recognition — extracting text from images via Google ML Kit on-device'],
            ['CRUD', 'Create, Read, Update, Delete database operations'],
            ['PDO', 'PHP Data Objects — parameterized database access layer preventing SQL injection'],
            ['DLT', 'Distributed Ledger Technology — TRAI telecom registration required for commercial Indian SMS'],
            ['SMTP', 'Simple Mail Transfer Protocol — used via Gmail App Password for Email OTP delivery'],
            ['E.164', 'International phone number format (e.g. +919876543210)'],
            ['API / REST', 'Application Programming Interface / Representational State Transfer over HTTP/HTTPS JSON'],
            ['SQLite / FFI', 'Embedded relational database on-device; Foreign Function Interface for desktop tests'],
            ['FLAG_INSISTENT', 'Android Notification flag (0x4) causing alarm audio to loop until acted upon'],
            ['RTM', 'Requirements Traceability Matrix linking requirements to code and tests'],
        ],
        col_widths=[1.55, 5.45], font_size=8.5
    )

    add_h2(doc, '1.5 Document Overview & References')
    add_body(
        doc,
        'Sections 2–4 present the system context, layered architecture, and external interfaces. Section 5 specifies all 42 '
        'functional requirements. Sections 6–7 detail the PHP backend API contracts and dual database schemas (SQLite v4 & MySQL 8). '
        'Sections 8–10 cover NFRs, QA results, and traceability. Section 11 provides clinical, permission, and dependency appendices.'
    )
    add_bullet(doc, 'IEEE Std 830-1998: IEEE Recommended Practice for Software Requirements Specifications.')
    add_bullet(doc, 'Flutter Documentation (Dart 3.12, Material 3): https://docs.flutter.dev')
    add_bullet(doc, 'Google ML Kit Text Recognition v2 (On-Device): https://developers.google.com/ml-kit/vision/text-recognition')
    add_bullet(doc, 'Firebase Authentication (Phone Auth): https://firebase.google.com/docs/auth/android/phone-auth')
    add_bullet(doc, 'Android Exact Alarm & Full-Screen Intent Guidelines (API 31–37): https://developer.android.com')
    doc.add_page_break()


def build_section_2(doc):
    add_h1(doc, '2. Overall Description')

    add_h2(doc, '2.1 Product Perspective')
    add_body(
        doc,
        'Medicine Reminder App operates as an offline-first mobile application backed by a local SQLite v4 database and native '
        'Android OS alarm services, integrated with Firebase Phone Auth (project e-com-e41a4), Gmail SMTP, optional commercial '
        'SMS gateways (Fast2SMS, MSG91, Twilio), and an accompanying PHP 8 + MySQL 8 REST backend for cloud synchronization, '
        'centralized authentication, and server-side secret protection.'
    )
    add_figure(doc, 'srs_v2_context.png', 'Figure 1: System Context Diagram showing actors, device services, Firebase, OTP gateways, and PHP/MySQL backend.', 6.5)

    add_h2(doc, '2.2 High-Level Architecture Overview')
    add_body(
        doc,
        'The frontend follows the clean Provider + Repository architectural pattern separating UI screens, state management '
        '(MedicineProvider), data orchestration (MedicineRepository), domain services (7 specialized services), and persistence '
        '(StorageService). Native Android features (AccountManager Google Picker, looping MediaPlayer alarm ringtone, vibration, '
        'and system settings intents) are bridged through the dedicated MethodChannel "medicine_reminder/device".'
    )
    add_figure(doc, 'srs_v2_architecture.png', 'Figure 2: Full-Stack Layered System Architecture (Flutter, Native Kotlin, Firebase, OTP Gateways & PHP/MySQL).', 6.55)

    add_h2(doc, '2.3 User Classes and Characteristics')
    add_styled_table(
        doc,
        ['User Class', 'Description', 'Primary Features Used', 'Technical Proficiency'],
        [
            ['Patient / Daily User', 'Primary individual managing personal medication routines', 'Login/OTP, Home Dashboard, Alarms, History, Medicine Details', 'Basic smartphone user'],
            ['Caregiver / Family Member', 'Switches between separate user accounts on a shared device', 'Google/Email/Mobile Account Switcher, Isolated Dashboards, Scanner', 'Basic–Moderate'],
            ['Administrator / DevOps', 'Configures SMTP/SMS gateways, PHP backend, MySQL DB & Play Store releases', 'Settings SMTP/SMS Setup, PHP API env vars, Firebase Console', 'Advanced technical'],
        ],
        col_widths=[1.45, 2.00, 2.30, 1.25], font_size=8.4
    )

    add_h2(doc, '2.4 Operating Environment')
    add_styled_table(
        doc,
        ['Component', 'Supported Environment / Version'],
        [
            ['Mobile Client (Primary)', 'Android 7.0+ (API 24+) up to Android 17 (API 37); verified on CPH2381 (API 34) & motorola edge 60 fusion (API 37)'],
            ['Mobile Client (Secondary)', 'iOS 13+ (Darwin notifications, local SQLite, image picker, ML Kit OCR)'],
            ['Web Client', 'Chrome / Edge via sqflite_common_ffi_web 1.1.3 (in-app foreground alarm dialog; native OCR/exact alarms require mobile)'],
            ['Backend Server (Optional / Prod)', 'PHP 8.0+ (strict_types, PDO), Apache/Nginx with HTTPS/TLS, MySQL 8.0+ or MariaDB 10.4+'],
            ['Cloud Services', 'Firebase Project e-com-e41a4 (Core 5.3.0, Auth 7.2.0), Google ML Kit On-Device Text Recognition'],
            ['Build Toolchain', 'Flutter SDK (Dart ^3.12.2), AGP 9.0.1, Kotlin 2.3.20, Java 17 with coreLibraryDesugaring 2.1.4'],
        ],
        col_widths=[2.00, 5.00], font_size=8.5
    )

    add_h2(doc, '2.5 Design and Implementation Constraints')
    add_bullet(doc, 'Telecom & Billing Gate: Commercial Indian SMS delivery (Fast2SMS, MSG91, Twilio) and live arbitrary-number Firebase Phone Auth SMS require operator billing/DLT registration outside app code. Test phone numbers on Firebase and Gmail SMTP Email OTP operate at zero cost.')
    add_bullet(doc, 'Android Exact Alarm Policy (API 31+): SCHEDULE_EXACT_ALARM is disabled by default on Android 14+ and must be granted by the user in system Settings (in-app shortcut provided). Fallback uses inexactAllowWhileIdle.')
    add_bullet(doc, 'Android Notification Channels (API 26+): Channel importance, sound, and vibration are immutable after creation; therefore versioned channel IDs (medicine_alarm_v2_*) are used.')
    add_bullet(doc, 'Google Play Store Secret Hygiene: Production builds must migrate SMTP/SMS API credentials from client SharedPreferences to the PHP backend endpoints.')
    add_bullet(doc, 'Unique Package ID: Before Play Store upload, applicationId must be changed from com.example.medicine_reminder_app and signed with a production upload keystore.')

    add_h2(doc, '2.6 Assumptions and Dependencies')
    add_bullet(doc, 'Users grant notification, camera, and exact-alarm permissions on Android 13/14+ devices for full alarm and OCR capabilities.')
    add_bullet(doc, 'Active internet connectivity is required only for live Email/SMS OTP delivery, Firebase Phone Auth, and optional PHP backend API calls; medication tracking, alarms, history, and ML Kit OCR operate 100% offline.')
    add_bullet(doc, 'The Smart Medicine Scanner assists data entry and is not a substitute for professional medical or pharmacist verification.')
    doc.add_page_break()


def build_section_3(doc):
    add_h1(doc, '3. System Architecture (Frontend, Native Android & Backend)')

    add_h2(doc, '3.1 Frontend Architecture — Complete Flutter Inventory (lib/)')
    add_body(doc, 'The Flutter application comprises 40 Dart source files organized into clean, cohesive modules:')
    fe_rows = [
        ['Entry Point', 'lib/main.dart', 'Initializes Firebase (Android), sqflite FFI web factory, Provider graph, lifecycle observer & full-screen AlarmRingingScreen router'],
        ['Core', 'core/constants/app_constants.dart', 'App metadata, spacing/radii tokens, SQLite DB name & version (v4), table & channel constants'],
        ['Core', 'core/theme/app_theme.dart', 'Material 3 light & dark themes (Terracotta #B85C38 primary, Warm Sand #F6F1E8 background)'],
        ['Core', 'core/utils/datetime_utils.dart', 'Date/time formatting, TimeOfDay <-> HH:mm conversion, day comparison helpers'],
        ['Core', 'core/utils/password_utils.dart', 'Pure-Dart salted SHA-256 hashing & verification helper for local account credentials'],
        ['Models', 'models/medicine.dart', 'Medicine entity with userId, sentinel-safe copyWith (supports clearing nulls), SQLite Map codecs'],
        ['Models', 'models/medicine_intake.dart', 'MedicineIntake entity with userId, status (taken/skipped/missed/pending), sentinel-safe copyWith'],
        ['Models', 'models/app_image.dart', 'Cross-platform image wrapper (asset, file, memory bytes)'],
        ['Models', 'models/scanner_models.dart', 'ScannerMode, MatchConfidence, ScannedPackageResult, ScannedPrescriptionItem/Result'],
        ['State / Repo', 'providers/medicine_provider.dart', 'Central ChangeNotifier: multi-user session, OTP state (5-min expiry, 5-attempt lockout), foreground alarm monitor, saved accounts, CRUD, image cache'],
        ['State / Repo', 'repositories/medicine_repository.dart', 'User-scoped DB calls, reminder sync with skipTodayKeys, exact-alarm warnings, test alarm trigger'],
        ['Screens (Auth)', 'screens/auth/splash_screen.dart', 'Displays app logo & waits for provider load, routes to MainShell or LoginScreen'],
        ['Screens (Auth)', 'screens/auth/login_screen.dart', 'Email login, native Android Google Account Picker, Facebook/X Account Chooser, Mobile/Register/Forgot links'],
        ['Screens (Auth)', 'screens/auth/register_screen.dart', 'Full name/email/password registration gated by mandatory Email OTP verification'],
        ['Screens (Auth)', 'screens/auth/otp_verification_screen.dart', 'Reusable 6-digit Email OTP screen (Gmail SMTP delivery, never displays OTP on screen)'],
        ['Screens (Auth)', 'screens/auth/mobile_login_screen.dart', 'Phone login defaulting to Firebase Phone Auth (+91) with alternate Fast2SMS/MSG91/Twilio/PHP support'],
        ['Screens (Auth)', 'screens/auth/forgot_password_screen.dart', 'Local password reset with validation (and PHP endpoint template for server mailer)'],
        ['Screens (Core)', 'screens/main_shell.dart', '4-tab Material 3 NavigationBar shell using IndexedStack (Home, Medicines, History, Settings)'],
        ['Screens (Core)', 'screens/home/home_screen.dart', 'Progress ring card, Next Reminder card (TAKE button), date selector, Today\'s Medicines list'],
        ['Screens (Core)', 'screens/medicines/medicines_screen.dart', 'Searchable & filterable (All/Active/Inactive) medicine list with thumbnails and status'],
        ['Screens (Core)', 'screens/medicines/add_edit_medicine_screen.dart', 'Single/multi-medicine form, smart brand/generic + popular suggestions, photo picker, scanner launcher'],
        ['Screens (Core)', 'screens/medicines/medicine_details_screen.dart', 'Full medicine view, active/paused switch, edit/delete actions with cascade warning'],
        ['Screens (Core)', 'screens/history/history_screen.dart', 'Filterable intake logs by medicine dropdown, status chips, and date range picker'],
        ['Screens (Core)', 'screens/settings/settings_screen.dart', 'Notifications, sound, Exact Alarm shortcut, Test Alarm, Gmail SMTP & SMS Gateway setup, theme, logout, danger zone'],
        ['Screens (Special)', 'screens/alarm/alarm_ringing_screen.dart', 'Full-screen pulsing alarm screen with MARK TAKEN, Snooze 10m, and Dismiss controls'],
        ['Screens (Special)', 'screens/scanner/smart_scanner_screen.dart', 'Mode switcher (Package/Rx), Camera/Gallery picker, rotation, ML Kit OCR invocation, error dialog, PHP URL dialog'],
        ['Screens (Special)', 'screens/scanner/scanner_review_screen.dart', 'Editable review cards, confidence badges, "Needs confirmation" warnings, clinical frequency chips'],
        ['Services', 'services/notification_service.dart', 'v2 alarm channels, FLAG_INSISTENT, legacy TZ normalization, snooze, bg isolate action handler, skipTodayKeys'],
        ['Services', 'services/storage_service.dart', 'SQLite v4 init/migrations (v1->v4), userId-scoped CRUD, cross-platform image storage (disk & Web BLOB)'],
        ['Services', 'services/scanner_service.dart', 'Real Google ML Kit OCR, strict medical validation gate, fuzzy OCR matching, InvalidScanException'],
        ['Services', 'services/medicine_recommendation_service.dart', '700+ medicine catalogue, brand+generic search, popular suggestions, Levenshtein & homoglyph matcher'],
        ['Services', 'services/otp_email_service.dart', 'Real Gmail SMTP OTP sender (mailer 7.3.1) with HTML template, --dart-define & in-app config'],
        ['Services', 'services/sms_otp_service.dart', 'Multi-provider SMS OTP (Firebase default, Fast2SMS route:q, MSG91 v5, Twilio Basic Auth, Custom PHP)'],
        ['Services', 'services/firebase_phone_auth_service.dart', 'Firebase Auth verifyPhoneNumber, SMS auto-retrieval, resend token, friendly error mapping'],
        ['Widgets', 'widgets/custom_button.dart', 'Animated tactile button (primary/secondary/text, loading state)'],
        ['Widgets', 'widgets/custom_card.dart', 'Reusable rounded Material card container with warm border styling'],
        ['Widgets', 'widgets/responsive_container.dart', 'Centers content cleanly up to maxWidth 600px for tablets/web'],
        ['Widgets', 'widgets/app_image_widget.dart', 'Cross-platform image renderer with graceful icon fallback'],
        ['Widgets', 'widgets/email_otp_config_dialog.dart', 'In-app Gmail SMTP sender & 16-char App Password setup dialog'],
        ['Widgets', 'widgets/sms_gateway_config_dialog.dart', 'Dynamic multi-provider SMS gateway configuration dialog'],
    ]
    add_styled_table(doc, ['Layer', 'File Path', 'Responsibility'], fe_rows, col_widths=[1.05, 2.55, 3.40], font_size=7.7)

    add_h2(doc, '3.2 Native Android Platform Layer')
    add_body(
        doc,
        'Implemented in android/app/src/main/kotlin/com/example/medicine_reminder_app/MainActivity.kt and configured via '
        'android/app/src/main/AndroidManifest.xml, gradle/build.gradle.kts, and proguard-rules.pro:'
    )
    add_styled_table(
        doc,
        ['MethodChannel Method', 'Platform API Used', 'Behavior'],
        [
            ['getTimeZone', 'java.util.TimeZone.getDefault().id', 'Returns device IANA/legacy zone ID (normalized by NotificationService)'],
            ['pickGoogleAccount', 'AccountManager.newChooseAccountIntent("com.google")', 'Opens Android\'s real native "Choose an account" sheet with phone Google accounts; handles cancellation cleanly'],
            ['startAlarmRingtone', 'MediaPlayer (USAGE_ALARM, isLooping=true) + VibratorManager', 'Plays device TYPE_ALARM tone continuously at alarm volume + repeating waveform vibration (skipped for Silent)'],
            ['stopAlarmRingtone', 'MediaPlayer.stop/release + Vibrator.cancel', 'Immediately halts ringing audio & vibration on Taken, Snooze, Dismiss, Logout, or onDestroy'],
            ['openExactAlarmSettings', 'Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM', 'Deep-links user directly to Alarms & reminders permission screen on Android 12+'],
            ['openNotificationSettings', 'Settings.ACTION_APP_NOTIFICATION_SETTINGS', 'Deep-links user to app notification settings if blocked'],
        ],
        col_widths=[1.65, 2.35, 3.00], font_size=8.1
    )
    add_body(
        doc,
        'Manifest components include ActionBroadcastReceiver (for background Mark Taken / Snooze 10m actions), '
        'ScheduledNotificationReceiver, and ScheduledNotificationBootReceiver (restoring alarms after device reboot, quick boot, '
        'or app update). MainActivity sets showWhenLocked="true" and turnScreenOn="true" for lock-screen alarm wake-up. '
        'ProGuard rules retain Gson TypeToken and flutter_local_notifications models for safe release builds.',
        bold_prefix='Broadcast Receivers & Window Flags: '
    )

    add_h2(doc, '3.3 Backend Architecture (PHP 8 + MySQL 8)')
    add_body(
        doc,
        'The backend/ directory provides a production-ready REST API implementing strict typing, CORS preflight handling, '
        'PDO prepared statements (SQL-injection resistant), password_hash/password_verify (bcrypt/Argon2), SHA-256 hashed '
        'Bearer session tokens valid for 30 days, and transactional bulk inserts. See Section 6 for the complete API contract.'
    )
    doc.add_page_break()


def build_section_4(doc):
    add_h1(doc, '4. External Interface Requirements')

    add_h2(doc, '4.1 User Interfaces & Visual Design System')
    add_body(
        doc,
        'The app uses a calm, high-contrast Material 3 palette designed for readability by patients of all ages, supporting '
        'both Light and Dark themes (plus System mode):'
    )
    add_styled_table(
        doc,
        ['Design Token', 'Light Theme Hex', 'Dark Theme Hex', 'Usage'],
        [
            ['Primary (Terracotta)', '#B85C38', '#D47A55', 'Buttons, active nav icon, headers, progress gradient'],
            ['Secondary', '#D98B68', '#E09A78', 'Focus borders, secondary highlights'],
            ['Tertiary (Gold)', '#E7A83E', '#E5B45B', 'Upcoming / Skipped indicators, reminder icon'],
            ['Success (Olive Gold)', '#B7A45B', '#A3914E', 'Taken doses, adherence completion'],
            ['Error (Brick Red)', '#B94A48', '#E06B67', 'Missed doses, destructive actions, validation errors'],
            ['Background', '#F6F1E8 (Warm Sand)', '#181513', 'Global scaffold background'],
            ['Surface / Cards', '#FFFDFC (Cream)', '#24201D', 'Cards, inputs, dialogs, bottom navigation bar'],
        ],
        col_widths=[1.65, 1.50, 1.35, 2.50], font_size=8.4
    )
    add_body(
        doc,
        'Primary navigation flows linearly through SplashScreen -> LoginScreen (or MainShell if already logged in). '
        'MainShell hosts four persistent IndexedStack tabs (Home, Medicines, History, Settings) with disabled FAB Hero tags '
        '(heroTag: null) preventing cross-tab transition crashes. Auxiliary modal routes include AddEditMedicineScreen, '
        'MedicineDetailsScreen, SmartScannerScreen -> ScannerReviewScreen, OtpVerificationScreen, MobileLoginScreen, '
        'ForgotPasswordScreen, RegisterScreen, and full-screen AlarmRingingScreen.'
    )

    add_h2(doc, '4.2 Hardware Interfaces')
    add_bullet(doc, 'Camera & Image Storage: Rear camera and gallery accessed via image_picker 1.2.3 for medicine photos and OCR scanning (JPEG/PNG/WebP, max 1600x1600 for scans, 600x600 for thumbnails).')
    add_bullet(doc, 'Audio Output (Alarm Stream): Native MediaPlayer outputs looping ringtone through Android USAGE_ALARM stream so alarms ring even when media volume is muted.')
    add_bullet(doc, 'Vibration Motor: Repeating haptic waveform via VibratorManager (API 31+) / Vibrator (legacy) until user responds.')
    add_bullet(doc, 'Display / Lock Screen: Wakes device screen and renders AlarmRingingScreen over the lock screen via showWhenLocked / turnScreenOn and fullScreenIntent.')

    add_h2(doc, '4.3 Software Interfaces')
    add_styled_table(
        doc,
        ['External Software / SDK', 'Interface Type', 'Purpose'],
        [
            ['Firebase Core 5.3.0 & Auth 7.2.0', 'Android Native SDK (e-com-e41a4)', 'Phone Auth SMS OTP dispatch, auto-retrieval, verification & test numbers'],
            ['Google ML Kit Text Recognition 1.0.3', 'On-Device Native Library', 'Offline Latin OCR for medicine packages and prescriptions'],
            ['flutter_local_notifications 17.2.4', 'Platform Channel + Receivers', 'Exact/inexact scheduled notifications, v2 channels, FLAG_INSISTENT, actions'],
            ['Android AccountManager', 'MethodChannel (Kotlin)', 'Native system Google "Choose an account" sheet'],
            ['Gmail SMTP (mailer 7.3.1)', 'SMTP over TLS (port 465/587)', 'Real HTML 6-digit Email OTP delivery without backend server'],
            ['Fast2SMS / MSG91 / Twilio APIs', 'HTTPS REST (http 1.7.0)', 'Optional commercial SMS OTP providers'],
            ['PHP 8 + MySQL 8 Backend', 'HTTPS REST JSON + Bearer Token', 'Production cloud auth, bulk medicine sync, and OCR proxy'],
            ['SQLite (sqflite 2.4.3)', 'Embedded RDBMS', 'Offline-first per-user local data storage (v4 schema)'],
        ],
        col_widths=[2.20, 2.00, 2.80], font_size=8.3
    )

    add_h2(doc, '4.4 Communication Interfaces')
    add_bullet(doc, 'All external REST calls (Fast2SMS, MSG91, Twilio, PHP API) use HTTPS/TLS with JSON payloads (except Twilio form-urlencoded with HTTP Basic Auth) and 20-second request timeouts.')
    add_bullet(doc, 'Gmail SMTP uses TLS-encrypted authentication via a 16-character Google App Password (never the user\'s regular account password).')
    add_bullet(doc, 'PHP backend endpoints expose CORS headers (Access-Control-Allow-Origin, Methods, Headers) and authenticate protected routes using Authorization: Bearer <token> verified against hashed tokens in user_sessions.')
    doc.add_page_break()


def build_section_5(doc):
    add_h1(doc, '5. Functional Requirements (FR-01 – FR-42)')

    add_h2(doc, '5.1 Authentication, Account Chooser & Universal OTP Verification')
    add_figure(doc, 'srs_v2_auth_flow.png', 'Figure 4: Multi-Provider Authentication, Native Account Picker & Mandatory OTP Verification Flow.', 6.5)
    add_styled_table(
        doc,
        ['ID', 'Requirement', 'Priority', 'Description & Error Handling'],
        [
            ['FR-01', 'Splash Session Check', 'High', 'Waits up to 5s for MedicineProvider.loadData() then routes to MainShell if logged in, else LoginScreen.'],
            ['FR-02', 'Email Registration + OTP', 'High', 'Validates name, RFC-safe email regex, password >= 6 chars, and confirm match. Requires 6-digit Email OTP verification before saving user with salted SHA-256 hash. Rejects duplicate email.'],
            ['FR-03', 'Email Login + OTP', 'High', 'Validates credentials first (supports colon in name/password and auto-upgrades legacy plaintext entries), then requires Email OTP before activating session.'],
            ['FR-04', 'Native Google Account Picker', 'High', 'On Android, tapping Continue with Google launches AccountManager system picker listing phone Google accounts. Cancelling returns silently; picking derives display name & proceeds to Email OTP.'],
            ['FR-05', 'Facebook / X Account Chooser', 'Medium', 'Opens in-app chooser listing saved accounts (initials avatar, remove button, "Use another account") then requires Email OTP verification.'],
            ['FR-06', 'Mandatory Universal OTP Screen', 'High', 'OtpVerificationScreen sends real 6-digit code via Gmail SMTP (NEVER displays OTP on screen), enforces 5-min expiry, 30s resend timer, and max 5 wrong attempts lockout.'],
            ['FR-07', 'Mobile Login — Firebase Auth', 'High', 'Default provider uses Firebase verifyPhoneNumber (+91 E.164), supports Android SMS auto-retrieval & resend token, maps Firebase error codes clearly (e.g. operation-not-allowed, billing-not-enabled).'],
            ['FR-08', 'Alternate SMS Gateways', 'Medium', 'Supports Fast2SMS (Quick SMS route: q — no DLT/website verification needed), MSG91 v5, Twilio Basic Auth, and Custom PHP Backend via Settings dialog.'],
            ['FR-09', 'Password Reset', 'Medium', 'Allows resetting password for local email accounts (validates email existence + min 6 chars). Server endpoint provided for emailed tokens.'],
            ['FR-10', 'Multi-User Data Isolation', 'High', 'Every account (email/Google/Facebook/X/mobile) binds repository.activeUserId; logging in clears prior in-memory state and loads ONLY that user\'s medicines, intakes, images, theme, sound, and alarms.'],
            ['FR-11', 'Secure Logout Cleanup', 'High', 'Logout immediately stops any ringing alarm, cancels all scheduled OS alarms for the departing user, wipes in-memory lists/cache, clears session flags, and routes to LoginScreen.'],
        ],
        col_widths=[0.55, 1.55, 0.65, 4.25], font_size=8.0
    )

    add_h2(doc, '5.2 Home Dashboard & Adherence Tracking')
    add_styled_table(
        doc,
        ['ID', 'Requirement', 'Priority', 'Description & Error Handling'],
        [
            ['FR-12', 'Today\'s Adherence Card', 'High', 'Animated circular progress ring displaying takenCount / totalCount percentage (NaN-safe, 0% when empty).'],
            ['FR-13', 'Next Upcoming Reminder', 'High', 'Highlights the earliest future pending dose for today with quick TAKE button. Guarded lookup avoids StateError if medicine was removed.'],
            ['FR-14', 'Date Picker Schedule View', 'Medium', 'Users can browse past/future dates (+/- 30 days); missing intake records are auto-generated (past -> missed, future -> pending).'],
            ['FR-15', 'Quick Dose Logging', 'High', 'One-tap Taken / Skipped / Reset-to-Pending buttons; resetting to pending clears actualTime to null via sentinel copyWith.'],
        ],
        col_widths=[0.55, 1.55, 0.65, 4.25], font_size=8.0
    )

    add_h2(doc, '5.3 Medicine Management & Smart Suggestions')
    add_styled_table(
        doc,
        ['ID', 'Requirement', 'Priority', 'Description & Error Handling'],
        [
            ['FR-16', 'Add Medicine (Single & Bulk)', 'High', 'Supports adding one or multiple medicine cards in one submission. Uses TextEditingControllers for name, dosage, quantity, and notes so validation always reads live text before save.'],
            ['FR-17', 'Smart Autocomplete Suggestions', 'High', 'Shows popular medicines immediately on empty focus; searches 700+ catalogue entries by BOTH brand and generic name plus typo-tolerant fuzzy fallback. Tapping fills name, type, and dosage strength hint.'],
            ['FR-18', 'Dosage Types & Frequencies', 'High', 'Supports 10 types (Tablet, Capsule, Syrup, Injection, Drops, Inhaler, Ointment, Gel, Suspension, Other) and frequencies (Once–Four times daily, Custom) with duplicate time prevention.'],
            ['FR-19', 'Medicine Photo Attachment', 'Medium', 'Camera/Gallery picker saves image to app docs (disk on mobile, BLOB on Web) using sanitized file extension (handles blob: URLs). Removing photo clears imagePath cleanly via sentinel copyWith.'],
            ['FR-20', 'Edit Medicine & Sync Intakes', 'High', 'Updates DB record, refreshes pending today intake names/dosages, and reschedules OS alarms automatically.'],
            ['FR-21', 'Pause / Resume Toggle', 'High', 'Toggling isActive immediately adds or cancels scheduled OS alarms without deleting historical intake logs.'],
            ['FR-22', 'Delete Medicine Cascade', 'High', 'Confirmation dialog deletes medicine, removes attached photo file, cascades intake history removal, and cancels alarms.'],
        ],
        col_widths=[0.55, 1.55, 0.65, 4.25], font_size=8.0
    )

    add_h2(doc, '5.4 Real Phone Alarm & Notification Engine')
    add_figure(doc, 'srs_v2_alarm_flow.png', 'Figure 5: Real Phone Alarm Scheduling, Looping Ringtone, Background Snooze & Stop-on-Taken Lifecycle.', 6.5)
    add_styled_table(
        doc,
        ['ID', 'Requirement', 'Priority', 'Description & Error Handling'],
        [
            ['FR-23', 'Versioned Alarm Channels', 'High', 'Uses fresh Android channels (medicine_alarm_v2_default, _alert, _chime, _silent) so Android 8+ honors sound/vibration/importance changes.'],
            ['FR-24', 'Continuous Looping Alarm', 'High', 'Default/Alert channels enable FLAG_INSISTENT ([4]), ongoing=true, fullScreenIntent=true, Priority.max, USAGE_ALARM, and repeating vibration (10-min safety timeout). Foreground monitor also runs native looping MediaPlayer.'],
            ['FR-25', 'Full-Screen Alarm Ringing UI', 'High', 'AlarmRingingScreen renders over locked screens with pulsing icon, live clock, medicine/dosage details, and big MARK TAKEN, Snooze 10m, and Dismiss buttons.'],
            ['FR-26', 'Stop Alarm on Taken / Skipped', 'High', 'Tapping Taken or Skipped anywhere stops ringtone & vibrator immediately, cancels active + snoozed notifications, clears active alarm state, and reschedules repeating alarm strictly for tomorrow (skipTodayKeys).'],
            ['FR-27', 'Snooze 10 Minutes (Fg & Bg)', 'High', 'Supports snoozing both from the ringing screen and directly from the notification shade when app is backgrounded via @pragma("vm:entry-point") notificationTapBackground using exact sound payload index.'],
            ['FR-28', 'Timezone & Date-Range Safety', 'High', 'Normalizes legacy Java TZ IDs (e.g. Asia/Calcutta -> Asia/Kolkata). Skips expired medicines (endDate < today) and respects future startDates. Falls back cleanly to inexactAllowWhileIdle if exact alarms denied.'],
            ['FR-29', 'Reboot, Resume & Test Alarm', 'High', 'BootReceiver restores alarms after reboot; AppLifecycleState.resumed re-syncs alarms and refreshes exact-alarm warning. Settings provides Exact Alarm shortcut and Test Medicine Alarm trigger.'],
        ],
        col_widths=[0.55, 1.55, 0.65, 4.25], font_size=8.0
    )

    add_h2(doc, '5.5 Smart Medicine Scanner (On-Device ML Kit OCR)')
    add_figure(doc, 'srs_v2_scanner_flow.png', 'Figure 6: Smart Medicine Scanner Pipeline — Real ML Kit OCR, Strict Medical Validation & Fuzzy Matching.', 6.5)
    add_styled_table(
        doc,
        ['ID', 'Requirement', 'Priority', 'Description & Error Handling'],
        [
            ['FR-30', 'Dual Capture Modes', 'High', 'Supports Medicine Package mode and Doctor\'s Prescription mode via Camera or Gallery with 90-degree rotation preview.'],
            ['FR-31', 'Real On-Device ML Kit OCR', 'High', 'Processes real camera/gallery images offline via google_mlkit_text_recognition (no hardcoded mock output on real photos). Properly closes TextRecognizer in finally block.'],
            ['FR-32', 'Strict Non-Medical Rejection', 'High', 'Rejects random photos (selfies, walls, food, receipts, birthday cards, blank/blurry images) throwing InvalidScanException with clear Retake / Choose Gallery dialog. Prevents short-word false positives (e.g. "Alex").'],
            ['FR-33', 'Fuzzy OCR Typo Recovery', 'High', 'Normalizes homoglyphs (0->o, 1->l, 5->s), checks 2-word phrases before single words, and applies Levenshtein distance matching (e.g. "Paracetam0l" -> "Paracetamol", "Am0xicillin" -> "Amoxicillin").'],
            ['FR-34', 'Clinical Safety Parsing', 'High', 'Preserves OD, BD, TDS, QID, HS, SOS abbreviations and word-boundary food timings (AC/PC/BF/AF) so "aceclofenac" never falsely flags "Before food". Unreadable fields marked "Needs confirmation".'],
            ['FR-35', 'Review & Bulk Load to Form', 'High', 'ScannerReviewScreen displays confidence badges, editable fields, alternative matches, and add/remove cards before transferring confirmed medicines into AddEditMedicineScreen.'],
        ],
        col_widths=[0.55, 1.55, 0.65, 4.25], font_size=8.0
    )

    add_h2(doc, '5.6 Intake History, Settings & Backend Operations')
    add_styled_table(
        doc,
        ['ID', 'Requirement', 'Priority', 'Description & Error Handling'],
        [
            ['FR-36', 'Multi-Filter Intake History', 'Medium', 'Filter logs by Medicine dropdown (guarded against deleted IDs), Status chips (All/Taken/Skipped/Missed), and Date Range picker.'],
            ['FR-37', 'Relative Date Formatting', 'Low', 'Displays "Today", "Yesterday", or formatted "d MMM yyyy" with status color pills.'],
            ['FR-38', 'Per-User Preferences', 'Medium', 'Stores theme mode (Light/Dark), notifications enabled, and reminder sound per active user ID. Changing sound immediately reschedules alarms on the new v2 channel.'],
            ['FR-39', 'In-App OTP Config Dialogs', 'Medium', 'EmailOtpConfigDialog (Gmail + 16-char App Password) and SmsGatewayConfigDialog (Firebase / Fast2SMS / MSG91 / Twilio / PHP) persist settings securely without hardcoding secrets.'],
            ['FR-40', 'User-Scoped Danger Zone', 'High', 'Clear History deletes only the active user\'s history; Reset All Data wipes only the active user\'s medicines/logs and cancels alarms.'],
            ['FR-41', 'PHP Auth & Session APIs', 'Medium', '9 REST endpoints implement bcrypt registration/login, OAuth token verification, OTP generation/verification, password reset tokens, and Bearer sessions.'],
            ['FR-42', 'PHP Bulk Create & OCR APIs', 'Medium', 'bulk-create.php runs transactional inserts bound to authenticated user_id; extract-package.php and extract-prescription.php validate MIME/size and guard OCR_SERVICE_API_KEY.'],
        ],
        col_widths=[0.55, 1.55, 0.65, 4.25], font_size=8.0
    )
    doc.add_page_break()


def build_section_6(doc):
    add_h1(doc, '6. Backend & REST API Specification (PHP 8 + MySQL 8)')

    add_h2(doc, '6.1 Shared Database & Auth Helper (backend/config/db.php)')
    add_body(
        doc,
        'All backend endpoints include db.php with declare(strict_types=1). It initializes PDO with ERRMODE_EXCEPTION, '
        'FETCH_ASSOC, and EMULATE_PREPARES=false, and exposes five reusable helpers:'
    )
    add_bullet(doc, 'sendJsonResponse(int $code, array $data): Sets HTTP status, UTF-8 JSON content type, outputs pretty-printed JSON, and terminates.')
    add_bullet(doc, 'authenticateUser(PDO $pdo): ?string: Extracts Bearer token from Authorization header, hashes with SHA-256, verifies active unexpired row in user_sessions, and returns authenticated user_id.')
    add_bullet(doc, 'generateUuidV4(): string: Cryptographically random UUID v4 generator via random_bytes(16).')
    add_bullet(doc, 'createUserSession(PDO $pdo, string $userId): string: Issues 64-hex-char random Bearer token, stores SHA-256 hash in user_sessions (30-day TTL).')
    add_bullet(doc, 'handleCors(string $methods) & readJsonBody(): Standardizes CORS preflight OPTIONS responses and safe JSON decoding.')

    add_h2(doc, '6.2 Complete REST API Endpoint Inventory (12 Endpoints)')
    api_rows = [
        ['POST', '/api/auth/register.php', 'Public', '{name, email, password}', '201 {token, user}', '405, 409 duplicate, 422 invalid'],
        ['POST', '/api/auth/login.php', 'Public', '{email, password}', '200 {token, user}', '401 invalid creds, 422'],
        ['POST', '/api/auth/google_login.php', 'Public', '{id_token}', '200 {token, user}', '401 invalid token, 503 missing env'],
        ['POST', '/api/auth/facebook_login.php', 'Public', '{access_token}', '200 {token, user}', '401 invalid token, 503 missing env'],
        ['POST', '/api/auth/x_login.php', 'Public', '{access_token}', '200 {token, user}', '401 invalid token, 503 missing env'],
        ['POST', '/api/auth/email_send_otp.php', 'Public', '{email}', '200 {message, expires_in_seconds: 300}', '422 invalid email, 503 missing SMTP'],
        ['POST', '/api/auth/mobile_send_otp.php', 'Public', '{mobile_number}', '200 {message, expires_in_seconds: 300}', '422 invalid phone, 503 missing SMS key'],
        ['POST', '/api/auth/mobile_verify_otp.php', 'Public', '{mobile_number, otp}', '200 {token, user}', '401 wrong/expired, 422'],
        ['POST', '/api/auth/forgot_password.php', 'Public', '{email}', '200 generic non-leaking message', '422 invalid email, 503 missing SMTP'],
        ['POST', '/api/medicines/bulk-create.php', 'Bearer', '{medicines: [...]}', '201 {message, inserted_ids}', '401 unauth, 400, 422, 500 rollback'],
        ['POST', '/api/scanner/extract-package.php', 'Optional', 'multipart image (<=10MB JPEG/PNG/WebP)', '200 {brand_name, generic_name, strength, form, manufacturer, confidence, raw_text}', '400 bad upload/MIME, 503 OCR unconfigured'],
        ['POST', '/api/scanner/extract-prescription.php', 'Optional', 'multipart image (<=12MB JPEG/PNG/WebP)', '200 {medicines: [...]}', '400 bad upload/MIME, 503 OCR unconfigured'],
    ]
    add_styled_table(doc, ['Method', 'Endpoint Path', 'Auth', 'Request Body', 'Success Response', 'Error Codes'], api_rows,
                     col_widths=[0.52, 1.88, 0.58, 1.45, 1.42, 1.15], font_size=7.4)

    add_h2(doc, '6.3 Backend Server Environment Variables')
    env_rows = [
        ['DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASS', 'MySQL PDO connection parameters (defaults: localhost, 3306, medicine_reminder_db, root, empty)'],
        ['GOOGLE_OAUTH_CLIENT_ID', 'Verifies audience claim (aud) against Google tokeninfo endpoint in google_login.php'],
        ['FACEBOOK_APP_SECRET', 'Computes HMAC-SHA256 appsecret_proof against Facebook Graph API in facebook_login.php'],
        ['X_OAUTH_CLIENT_ID', 'Gates server-side verification against api.x.com/2/users/me in x_login.php'],
        ['SMS_GATEWAY_API_KEY', 'Authorizes server-side SMS OTP dispatch in mobile_send_otp.php (Twilio/MSG91/Fast2SMS)'],
        ['SMTP_HOST, SMTP_USER, SMTP_PASS', 'Configures PHPMailer/SMTP for email_send_otp.php and forgot_password.php'],
        ['OCR_SERVICE_API_KEY', 'Authorizes optional cloud OCR fallback in extract-package.php and extract-prescription.php'],
    ]
    add_styled_table(doc, ['Environment Variable(s)', 'Purpose'], env_rows, col_widths=[2.65, 4.35], font_size=8.3)

    add_callout(
        doc, 'Production Security Note (Play Store Launch)',
        'Client-side Gmail SMTP App Passwords and Fast2SMS/MSG91/Twilio API keys are stored locally only for development/testing. '
        'Before publishing to Google Play, route OTP emails and SMS exclusively through the PHP backend endpoints (or Firebase Auth) '
        'so secrets are never bundled or entered on client devices.'
    )
    doc.add_page_break()


def build_section_7(doc):
    add_h1(doc, '7. Database Schema Specification (SQLite v4 & MySQL 8)')
    add_figure(doc, 'srs_v2_erd.png', 'Figure 3: Entity-Relationship Diagram covering both MySQL 8 Server Schema (8 tables) and SQLite v4 Local Schema (3 tables).', 6.55)

    add_h2(doc, '7.1 Local On-Device Database — SQLite v4 (medicine_reminder.db)')
    add_body(doc, 'Foreign keys are enabled via PRAGMA foreign_keys = ON. Non-destructive schema evolution: v1 (base tables) -> v2 (added imagePath) -> v3 (added medicine_images BLOB table) -> v4 (added userId columns & indexes for multi-user isolation).')

    add_h3(doc, 'Table: medicines (SQLite v4)')
    add_styled_table(
        doc,
        ['Column', 'Type', 'Constraints', 'Notes'],
        [
            ['id', 'TEXT', 'PRIMARY KEY', 'UUID v4 identifier'],
            ['userId', 'TEXT', 'NOT NULL DEFAULT \'\', INDEX', 'Owning account identifier (email/phone); scopes all queries'],
            ['name / dosage / type', 'TEXT', 'NOT NULL', 'Medicine name, strength/dosage string, form (Tablet, Capsule, etc.)'],
            ['frequency', 'TEXT', 'NOT NULL', 'Once a day, Twice a day, Three/Four times, Custom'],
            ['reminderTimes', 'TEXT', 'NOT NULL', 'Comma-separated 24h strings (e.g. "08:00,20:00")'],
            ['startDate / endDate', 'TEXT', 'NOT NULL', 'ISO-8601 date strings defining active alarm range'],
            ['notes / instructions', 'TEXT', 'NULL', 'Optional free-text notes & food timing instruction'],
            ['quantity', 'INTEGER', 'NULL', 'Optional remaining unit count'],
            ['isActive', 'INTEGER', 'NOT NULL DEFAULT 1', '1 = Active (alarms scheduled), 0 = Paused'],
            ['imagePath', 'TEXT', 'NULL', 'Relative photo filename (disk on mobile, BLOB key on Web)'],
            ['createdAt', 'TEXT', 'NOT NULL', 'ISO-8601 creation timestamp'],
        ],
        col_widths=[1.45, 0.90, 1.85, 2.80], font_size=8.0
    )

    add_h3(doc, 'Table: history & medicine_images (SQLite v4)')
    add_styled_table(
        doc,
        ['Table.Column', 'Type', 'Constraints', 'Notes'],
        [
            ['history.id', 'TEXT', 'PRIMARY KEY', 'Scoped key: <userHash>_<medicineId>_<yyyy-MM-dd>_<HHmm>'],
            ['history.userId', 'TEXT', 'NOT NULL DEFAULT \'\', INDEX', 'Owning account identifier'],
            ['history.medicineId', 'TEXT', 'NOT NULL, FK -> medicines(id) ON DELETE CASCADE', 'Cascades deletes automatically'],
            ['history.medicineName / dosage', 'TEXT', 'NOT NULL', 'Denormalized snapshot (auto-synced while pending)'],
            ['history.scheduledTime', 'TEXT', 'NOT NULL', '24h time string (HH:mm)'],
            ['history.actualTime', 'TEXT', 'NULL', 'ISO-8601 timestamp when taken/skipped; cleared to NULL when reset to pending'],
            ['history.status', 'TEXT', 'NOT NULL', 'taken | skipped | missed | pending'],
            ['history.date', 'TEXT', 'NOT NULL', 'Date string (yyyy-MM-dd)'],
            ['medicine_images.id / bytes', 'TEXT / BLOB', 'PRIMARY KEY / NOT NULL', 'Cross-platform binary image store used on Web'],
        ],
        col_widths=[1.95, 0.95, 2.00, 2.10], font_size=7.9
    )

    add_h2(doc, '7.2 Server Database — MySQL 8.0+ (backend/database/schema.sql)')
    add_styled_table(
        doc,
        ['Table Name', 'Primary Key', 'Foreign Keys / Indexes', 'Key Columns & Purpose'],
        [
            ['users', 'id (VARCHAR 36)', 'UNIQUE(email), IDX(email)', 'name, email, password_hash, phone, timestamps — master user record'],
            ['medicines', 'id (VARCHAR 36)', 'FK user_id -> users (CASCADE), IDX(user_id, is_active)', 'name, generic_name, dosage, type, frequency, reminder_times, start_date, end_date, notes, instructions, quantity, is_active, image_path'],
            ['medicine_intakes', 'id (VARCHAR 64)', 'FK medicine_id -> medicines (CASCADE), IDX(date)', 'scheduled_time, actual_time, status ENUM(taken,skipped,missed,pending), date'],
            ['scanned_prescriptions', 'id (VARCHAR 36)', 'FK user_id -> users (CASCADE)', 'scan_type ENUM(package,prescription), raw_ocr_text MEDIUMTEXT, detected_medicines_count'],
            ['user_auth_providers', 'id (VARCHAR 36)', 'UNIQUE(provider, provider_uid), FK user_id', 'Links email/google/facebook/x/mobile identities cleanly to one user'],
            ['user_sessions', 'token_hash (CHAR 64)', 'FK user_id -> users (CASCADE)', 'SHA-256 hashed Bearer tokens, expires_at (30-day TTL)'],
            ['mobile_otps', 'id (VARCHAR 36)', 'IDX(mobile_number)', 'bcrypt otp_hash, expires_at (5-min TTL), verified flag'],
            ['password_resets', 'id (VARCHAR 36)', 'FK user_id -> users (CASCADE)', 'SHA-256 token_hash, expires_at (30-min TTL), used flag'],
        ],
        col_widths=[1.40, 1.15, 1.95, 2.50], font_size=7.7
    )

    add_h2(doc, '7.3 Local Key-Value Map (SharedPreferences)')
    add_styled_table(
        doc,
        ['Key Pattern', 'Type', 'Purpose'],
        [
            ['is_logged_in, current_user_email, current_user_name, current_auth_provider', 'bool / String', 'Current active session metadata'],
            ['user_<normalized_identifier>', 'JSON String', 'Local account record (name, email/phone, salt, SHA-256 passwordHash, provider)'],
            ['theme_mode_<user>, notifications_enabled_<user>, reminder_sound_<user>', 'String / bool', 'Per-user appearance & alarm preferences'],
            ['v4_user_isolation_migrated, reminder_permissions_requested', 'bool', 'One-time safe migration & first-permission prompt guards'],
            ['otp_gmail_sender, otp_gmail_app_password', 'String', 'User-configured Gmail SMTP sender credentials'],
            ['sms_otp_provider, sms_otp_api_key, sms_otp_sender_or_sid, sms_otp_from_or_template, sms_otp_php_url', 'String', 'User-configured SMS OTP gateway settings'],
            ['php_scanner_api_url', 'String', 'Custom PHP REST backend base URL'],
        ],
        col_widths=[2.75, 0.90, 3.35], font_size=7.9
    )
    doc.add_page_break()


def build_section_8_9(doc):
    add_h1(doc, '8. Non-Functional Requirements (NFRs)')
    nfr_rows = [
        ['NFR-01', 'Performance', 'Cold start < 2.5s on mid-range Android devices; autocomplete filtering < 50ms across 700+ entries; on-device ML Kit OCR completes in ~0.5–2.5s depending on resolution.'],
        ['NFR-02', 'Reliability', 'Alarms survive app closure, screen lock, Doze mode (allowWhileIdle), and device reboot (BootReceiver). Inexact fallback guarantees reminders still fire if exact permission is denied.'],
        ['NFR-03', 'Security — Auth', 'Local passwords use random-salted SHA-256 (never plaintext); PHP backend uses password_hash/verify + SHA-256 Bearer tokens; OTPs NEVER render on screen, expire in 5 min, and lock out after 5 wrong attempts.'],
        ['NFR-04', 'Security — Database', 'Strict userId scoping isolates all multi-user records on-device. Backend uses PDO prepared statements with emulated prepares disabled to eliminate SQL injection.'],
        ['NFR-05', 'Privacy', 'All medicines, intake history, photos, and ML Kit prescription OCR remain 100% on-device by default with zero third-party analytics or ad tracking.'],
        ['NFR-06', 'Usability & Accessibility', 'Large touch targets (>= 48dp), high-contrast Terracotta/Charcoal palette, Light & Dark modes, clear validation messages, and one-tap alarm stop/snooze controls suitable for elderly users.'],
        ['NFR-07', 'Maintainability', 'Clean Provider + Repository + Services layering; dart lint clean (0 flutter analyze issues); modular unit, widget, and regression test suites.'],
        ['NFR-08', 'Compatibility', 'Android API 24–37 (verified on Android 14 & 17), iOS 13+, Web Chrome/Edge. Handles legacy Java timezone aliases and older v1–v3 SQLite databases via safe upgrades.'],
        ['NFR-09', 'Play Store Compliance', 'No abusive SEND_SMS permission; no fake/bypassed OTP flows; clear medical disclaimer on scanner; requires final package ID rename, release keystore, privacy policy URL, and Data Safety declaration.'],
    ]
    add_styled_table(doc, ['ID', 'Category', 'Specification'], nfr_rows, col_widths=[0.65, 1.45, 4.90], font_size=8.3)

    add_h1(doc, '9. Verification, Testing & QA Summary')

    add_h2(doc, '9.1 Automated Test Suite (23/23 Passing | 0 Analyzer Issues)')
    test_rows = [
        ['test/medicine_flow_test.dart', '4 tests', 'Full CRUD & reminder sync, sound switch, test alarm, colon-containing password + legacy upgrade + Google/Mobile/reset auth, sentinel copyWith clearing, Alice vs Bob multi-user isolation & alarm cancel on Taken'],
        ['test/notification_service_test.dart', '2 tests', 'Device timezone scheduling, exact->inexact fallback, legacy Asia/Calcutta->Kolkata normalization, expired medicine skip, Silent channel, FLAG_INSISTENT ([4]) + fullScreenIntent + ongoing alarm flags'],
        ['test/scanner_feature_test.dart', '6 tests', 'Package extraction, multi-medicine Rx parsing (OD/BD/TDS/HS/SOS), "Needs confirmation" flagging, OCR typo recovery (Paracetam0l/Am0xicillin), strict rejection of random non-medical photos (receipts, birthday cards)'],
        ['test/sms_otp_service_test.dart', '4 tests', 'Unconfigured Fast2SMS needsConfig error, Fast2SMS Quick SMS (route: q) header/body, Custom PHP backend serverVerifies=true, Twilio Basic Auth'],
        ['test/widget_test.dart', '7 tests', 'Scanner banner render, autocomplete ListTile Material fix, Add Medicine live dosage controller save, LoginScreen methods, native Android Google picker -> OTP screen, Email OTP hidden-code verification, fallback dialog safe controller disposal'],
    ]
    add_styled_table(doc, ['Test File', 'Count', 'Verified Coverage'], test_rows, col_widths=[2.20, 0.70, 4.10], font_size=8.1)

    add_h2(doc, '9.2 Physical Device Verification Matrix')
    dev_rows = [
        ['motorola edge 60 fusion (ZA222X53WM)', 'Android 17 (API 37)', 'Built, installed & live-debugged; caught & resolved controller-disposal crash, FAB Hero tag collision, ListTile Material warning, and background Snooze 10m handler'],
        ['CPH2381 (2c40fe4a)', 'Android 14 (API 34)', 'Built & verified with Firebase Phone Auth + ML Kit OCR + Gmail SMTP; live AlarmManager RTC_WAKEUP verified; INTERNET, POST_NOTIFICATIONS, CAMERA, USE_FULL_SCREEN_INTENT, VIBRATE, WAKE_LOCK granted; SCHEDULE_EXACT_ALARM requires user toggle'],
    ]
    add_styled_table(doc, ['Device', 'OS / API', 'Verification Result'], dev_rows, col_widths=[2.20, 1.35, 3.45], font_size=8.2)

    add_h2(doc, '9.3 Google Play Store Pre-Launch Checklist')
    ps_rows = [
        ['[ ]', 'Application ID', 'Rename com.example.medicine_reminder_app in build.gradle.kts & MainActivity.kt to unique reverse-domain ID (e.g. com.yourbrand.medicinereminder)'],
        ['[ ]', 'Release Signing Keystore', 'Generate upload JKS keystore, configure signingConfigs.release, and register release SHA-1/SHA-256 in Firebase Console'],
        ['[ ]', 'Move Secrets Server-Side', 'Route Email/SMS OTP through hosted PHP HTTPS backend or Firebase Auth (remove client-side SMTP/SMS key prompts for end users)'],
        ['[ ]', 'Firebase Phone Auth Billing', 'Enable Phone provider in e-com-e41a4 (link Blaze billing for live arbitrary-number SMS, or rely on free Google OAuth + Email OTP)'],
        ['[ ]', 'Play Console Policy Docs', 'Publish Privacy Policy URL, complete Data Safety form, justify SCHEDULE_EXACT_ALARM & USE_FULL_SCREEN_INTENT (Health/Medication alarm app)'],
        ['[ ]', 'App Bundle & Optimization', 'Build signed AAB (`flutter build appbundle --release`) and run internal testing track with ProGuard/R8 smoke test'],
    ]
    add_styled_table(doc, ['Done', 'Item', 'Required Action Before Publishing'], ps_rows, col_widths=[0.48, 1.72, 4.80], font_size=8.1)
    doc.add_page_break()


def build_section_10_11(doc):
    add_h1(doc, '10. Requirements Traceability Matrix (RTM)')
    rtm_rows = [
        ['FR-01 – FR-11', 'Auth, Account Chooser & OTP', 'login/register/otp/mobile/forgot screens, medicine_provider, otp_email_service, sms_otp_service, firebase_phone_auth_service, MainActivity.kt', 'auth/*.php, db.php', 'users, user_auth_providers, user_sessions, mobile_otps, password_resets', 'medicine_flow_test, sms_otp_service_test, widget_test'],
        ['FR-12 – FR-15', 'Dashboard & Intake Tracking', 'home_screen, medicine_provider, medicine_repository', '— (offline-first)', 'history (SQLite), medicine_intakes (MySQL)', 'medicine_flow_test'],
        ['FR-16 – FR-22', 'Medicine CRUD & Suggestions', 'add_edit/medicines/details screens, medicine_recommendation_service, storage_service', 'medicines/bulk-create.php', 'medicines, medicine_images', 'widget_test, medicine_flow_test'],
        ['FR-23 – FR-29', 'Alarm & Notification Engine', 'alarm_ringing_screen, notification_service, main.dart, MainActivity.kt, AndroidManifest.xml', '— (OS native)', 'history, medicines', 'notification_service_test, medicine_flow_test, device logs'],
        ['FR-30 – FR-35', 'Smart ML Kit OCR Scanner', 'smart_scanner_screen, scanner_review_screen, scanner_service, scanner_models', 'scanner/extract-*.php', 'scanned_prescriptions (MySQL)', 'scanner_feature_test, widget_test'],
        ['FR-36 – FR-40', 'History, Settings & Isolation', 'history_screen, settings_screen, email/sms config dialogs, storage_service', '— (local prefs)', 'SQLite userId idx, SharedPreferences', 'medicine_flow_test'],
        ['FR-41 – FR-42', 'PHP REST Backend Ops', 'scanner_service, sms_otp_service (API boundary)', 'All 12 PHP files + db.php', 'All 8 MySQL tables', 'sms_otp_service_test (mock HTTP)'],
    ]
    add_styled_table(doc, ['FR IDs', 'Module', 'Frontend / Native Files', 'Backend Files', 'DB Tables', 'Tests'], rtm_rows,
                     col_widths=[0.85, 1.15, 1.75, 0.95, 1.15, 1.15], font_size=7.4)

    add_h1(doc, '11. Appendices')

    add_h2(doc, 'Appendix A: Clinical Prescription Abbreviations Reference')
    add_styled_table(
        doc,
        ['Abbreviation', 'Latin / Clinical Meaning', 'App Schedule Mapping', 'Default Reminder Time(s)'],
        [
            ['OD / 1-0-0', 'Omni Die — Once daily', 'Once a day', '08:00'],
            ['BD / BID / 1-0-1', 'Bis in Die — Twice daily', 'Twice a day', '08:00, 20:00'],
            ['TDS / TID / 1-1-1', 'Ter Die Sumendus — Three times daily', 'Three times a day', '08:00, 14:00, 20:00'],
            ['QID / 1-1-1-1', 'Quater in Die — Four times daily', 'Four times a day', '08:00, 12:00, 16:00, 20:00'],
            ['HS', 'Hora Somni — At bedtime', 'Once a day (Night)', '21:30'],
            ['SOS / PRN', 'Si Opus Sit — As needed only', 'Custom (no auto-daily assumption)', 'User-selected'],
            ['AC / BF', 'Ante Cibum — Before food', 'Instruction: Before food', 'N/A (timing tag)'],
            ['PC / AF', 'Post Cibum — After food', 'Instruction: After food', 'N/A (timing tag)'],
        ],
        col_widths=[1.30, 2.35, 1.85, 1.50], font_size=8.2
    )

    add_h2(doc, 'Appendix B: Android Permissions Justification (AndroidManifest.xml)')
    add_styled_table(
        doc,
        ['Permission', 'Type', 'Justification'],
        [
            ['INTERNET', 'Normal', 'Gmail SMTP Email OTP, Firebase Phone Auth, optional SMS gateways & PHP API'],
            ['POST_NOTIFICATIONS', 'Runtime (API 33+)', 'Delivering medicine reminder & alarm notifications'],
            ['SCHEDULE_EXACT_ALARM', 'Special (API 31+)', 'Firing time-critical medication alarms at the exact scheduled minute'],
            ['USE_FULL_SCREEN_INTENT', 'Special / Manifest', 'Waking locked screen to display full-screen AlarmRingingScreen'],
            ['WAKE_LOCK', 'Normal', 'Ensuring CPU stays awake briefly while firing alarm & receiver'],
            ['VIBRATE', 'Normal', 'Repeating alarm vibration pattern for audible/silent accessibility'],
            ['RECEIVE_BOOT_COMPLETED', 'Normal', 'Restoring all active medicine alarms automatically after phone reboot'],
            ['CAMERA', 'Runtime', 'Capturing medicine photos, packaging labels, and doctor prescriptions for ML Kit OCR'],
        ],
        col_widths=[1.95, 1.25, 3.80], font_size=8.1
    )

    add_h2(doc, 'Appendix C: Key Package & Dependency Versions (pubspec.yaml)')
    add_styled_table(
        doc,
        ['Package', 'Constraint', 'Purpose'],
        [
            ['provider', '^6.1.2', 'Reactive state management (MedicineProvider)'],
            ['sqflite / sqflite_common_ffi_web / sqflite_common_ffi', '^2.3.3 / ^1.0.0 / ^2.4.0', 'Local SQLite storage (Android/iOS, Web, Desktop unit tests)'],
            ['flutter_local_notifications / timezone', '^17.2.1 / ^0.9.4', 'Exact/inexact scheduled alarms, v2 channels, IANA timezones'],
            ['firebase_core / firebase_auth', '^5.3.0 / ^7.2.0', 'Firebase Phone Auth SMS OTP (project e-com-e41a4)'],
            ['google_mlkit_text_recognition', '^1.0.3', 'Real on-device offline Latin OCR for Smart Scanner'],
            ['mailer', '^7.3.1', 'Real Gmail SMTP HTML Email OTP delivery'],
            ['http', '^1.7.0', 'HTTPS REST client for Fast2SMS, MSG91, Twilio & PHP backend'],
            ['image_picker / path_provider / path', '^1.0.7 / ^2.1.2 / ^1.9.0', 'Camera/gallery capture & persistent image file storage'],
            ['shared_preferences / intl / uuid', '^2.2.2 / ^0.19.0 / ^4.3.3', 'Per-user prefs, date/time formatting, UUID v4 generation'],
            ['cupertino_icons / flutter_lints', '^1.0.8 / ^6.0.0', 'iOS-style icons & Dart static analysis rules'],
        ],
        col_widths=[2.75, 1.55, 2.70], font_size=8.0
    )


def main():
    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    doc = Document()
    setup_styles(doc)
    configure_headers_footers(doc)

    build_cover_page(doc)
    build_toc_and_revisions(doc)
    build_section_1(doc)
    build_section_2(doc)
    build_section_3(doc)
    build_section_4(doc)
    build_section_5(doc)
    build_section_6(doc)
    build_section_7(doc)
    build_section_8_9(doc)
    build_section_10_11(doc)

    doc.save(OUT_PATH)
    size_kb = os.path.getsize(OUT_PATH) / 1024
    print(f'Successfully created: {OUT_PATH} ({size_kb:.1f} KB)')


if __name__ == '__main__':
    main()
