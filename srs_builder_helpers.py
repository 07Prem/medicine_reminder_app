# -*- coding: utf-8 -*-
"""
Master SRS Document Generator for Medicine Reminder App
Produces an IEEE-compliant Software Requirements Specification document (.docx)
and converts it directly to a print-ready PDF via Word COM Automation.
"""

import os
import sys
import docx
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn

def set_cell_background(cell, hex_color):
    """Sets background shading color for a table cell."""
    tcPr = cell._tc.get_or_add_tcPr()
    shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{hex_color}"/>')
    tcPr.append(shd)

def set_cell_margins(cell, top=100, bottom=100, left=150, right=150):
    """Sets internal padding for a table cell in dxa (1 pt = 20 dxa)."""
    tcPr = cell._tc.get_or_add_tcPr()
    tcMar = OxmlElement('w:tcMar')
    for m, val in [('top', top), ('bottom', bottom), ('left', left), ('right', right)]:
        node = OxmlElement(f'w:{m}')
        node.set(qn('w:w'), str(val))
        node.set(qn('w:type'), 'dxa')
        tcMar.append(node)
    tcPr.append(tcMar)

def set_table_borders(table, color="D3D3D3", sz="4", val="single"):
    """Applies clean subtle borders to a table."""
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
    """Configures headers and footers for the document."""
    for section in doc.sections:
        section.top_margin = Inches(1.0)
        section.bottom_margin = Inches(1.0)
        section.left_margin = Inches(1.0)
        section.right_margin = Inches(1.0)
        section.page_width = Inches(8.27)   # A4
        section.page_height = Inches(11.69) # A4
        section.different_first_page_header_footer = True

        header = section.header
        hp = header.paragraphs[0]
        hp.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        hrun = hp.add_run("Medicine Reminder App — Software Requirements Specification")
        hrun.font.name = "Calibri"
        hrun.font.size = Pt(8.5)
        hrun.font.color.rgb = RGBColor(120, 120, 120)

        footer = section.footer
        fp = footer.paragraphs[0]
        fp.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        frun = fp.add_run("Course Project: CPMAD | Academic Year 2025–2026")
        frun.font.name = "Calibri"
        frun.font.size = Pt(8.5)
        frun.font.color.rgb = RGBColor(120, 120, 120)

def add_styled_heading(doc, text, level):
    """Adds a numbered styled heading."""
    h = doc.add_heading(text, level=level)
    h.paragraph_format.keep_with_next = True
    if level == 1:
        h.paragraph_format.space_before = Pt(16)
        h.paragraph_format.space_after = Pt(6)
        for r in h.runs:
            r.font.name = "Calibri"
            r.font.size = Pt(16)
            r.font.bold = True
            r.font.color.rgb = RGBColor(31, 73, 125) # Professional Deep Navy
    elif level == 2:
        h.paragraph_format.space_before = Pt(12)
        h.paragraph_format.space_after = Pt(4)
        for r in h.runs:
            r.font.name = "Calibri"
            r.font.size = Pt(13)
            r.font.bold = True
            r.font.color.rgb = RGBColor(41, 37, 33) # Charcoal
    elif level == 3:
        h.paragraph_format.space_before = Pt(8)
        h.paragraph_format.space_after = Pt(2)
        for r in h.runs:
            r.font.name = "Calibri"
            r.font.size = Pt(11)
            r.font.bold = True
            r.font.color.rgb = RGBColor(70, 70, 70)
    return h

def add_styled_paragraph(doc, text="", bold_prefix="", space_after=4):
    """Adds a standard body paragraph with optional bold lead-in."""
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(space_after)
    p.paragraph_format.line_spacing = 1.15
    if bold_prefix:
        r_pre = p.add_run(bold_prefix)
        r_pre.font.name = "Calibri"
        r_pre.font.size = Pt(10)
        r_pre.font.bold = True
        r_pre.font.color.rgb = RGBColor(30, 30, 30)
    if text:
        r_txt = p.add_run(text)
        r_txt.font.name = "Calibri"
        r_txt.font.size = Pt(10)
        r_txt.font.color.rgb = RGBColor(40, 40, 40)
    return p

def add_callout(doc, title, text, box_type="NOTE"):
    """Adds a callout box for notes, constraints, or warnings."""
    table = doc.add_table(rows=1, cols=1)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    table.columns[0].width = Inches(6.27)
    
    cell = table.cell(0, 0)
    set_cell_margins(cell, top=120, bottom=120, left=180, right=180)
    
    if box_type == "WARNING":
        bg_color = "FFF4F2"
        border_color = "B94A48"
    elif box_type == "PROPOSED":
        bg_color = "F4F8FA"
        border_color = "2B7A78"
    else:
        bg_color = "F8F9FA"
        border_color = "1F497D"
        
    set_cell_background(cell, bg_color)
    
    # Left border highlight
    tcPr = cell._tc.get_or_add_tcPr()
    borders = parse_xml(
        f'<w:tcBorders {nsdecls("w")}>'
        f'  <w:left w:val="single" w:sz="24" w:space="0" w:color="{border_color}"/>'
        f'  <w:top w:val="none"/>'
        f'  <w:bottom w:val="none"/>'
        f'  <w:right w:val="none"/>'
        f'</w:tcBorders>'
    )
    tcPr.append(borders)
    
    cp = cell.paragraphs[0]
    cp.paragraph_format.space_after = Pt(2)
    cp.paragraph_format.line_spacing = 1.15
    r_t = cp.add_run(f"[{title}] ")
    r_t.font.name = "Calibri"
    r_t.font.size = Pt(9.5)
    r_t.font.bold = True
    r_t.font.color.rgb = RGBColor(31, 73, 125) if box_type != "WARNING" else RGBColor(185, 74, 72)
    
    r_body = cp.add_run(text)
    r_body.font.name = "Calibri"
    r_body.font.size = Pt(9.5)
    r_body.font.color.rgb = RGBColor(50, 50, 50)
    
    doc.add_paragraph().paragraph_format.space_after = Pt(4)

def add_diagram_figure(doc, img_filename, fig_num, title, explanation, width_inches=6.0):
    """Embeds a rendered diagram graphic with figure number, title, and explanation."""
    img_path = os.path.join("scratch_diagrams", img_filename)
    if not os.path.exists(img_path):
        p_err = doc.add_paragraph()
        p_err.add_run(f"[Diagram graphic file {img_filename} not found]").font.italic = True
        return
        
    p_img = doc.add_paragraph()
    p_img.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_img.paragraph_format.space_before = Pt(8)
    p_img.paragraph_format.space_after = Pt(3)
    p_img.paragraph_format.keep_with_next = True
    
    # Add picture
    run_img = p_img.add_run()
    run_img.add_picture(img_path, width=Inches(min(width_inches, 6.2)))
    
    # Caption
    p_cap = doc.add_paragraph()
    p_cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_cap.paragraph_format.space_after = Pt(4)
    p_cap.paragraph_format.keep_with_next = True
    r_cap_lbl = p_cap.add_run(f"Figure {fig_num}: {title}\n")
    r_cap_lbl.font.name = "Calibri"
    r_cap_lbl.font.size = Pt(9.5)
    r_cap_lbl.font.bold = True
    r_cap_lbl.font.color.rgb = RGBColor(31, 73, 125)
    
    r_cap_desc = p_cap.add_run(explanation)
    r_cap_desc.font.name = "Calibri"
    r_cap_desc.font.size = Pt(9.0)
    r_cap_desc.font.italic = True
    r_cap_desc.font.color.rgb = RGBColor(80, 80, 80)
    
    doc.add_paragraph().paragraph_format.space_after = Pt(4)

def create_table(doc, headers, data_rows, col_widths=None):
    """Creates a cleanly formatted table with shaded headers and padding."""
    table = doc.add_table(rows=len(data_rows) + 1, cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    set_table_borders(table)
    
    # Header Row
    hdr_cells = table.rows[0].cells
    for i, title in enumerate(headers):
        hdr_cells[i].text = title
        set_cell_background(hdr_cells[i], "E8EEF5") # Soft Slate Blue
        set_cell_margins(hdr_cells[i], top=120, bottom=120, left=120, right=120)
        p = hdr_cells[i].paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.LEFT
        for r in p.runs:
            r.font.name = "Calibri"
            r.font.size = Pt(9.5)
            r.font.bold = True
            r.font.color.rgb = RGBColor(20, 45, 80)
            
    # Data Rows
    for r_idx, row_data in enumerate(data_rows):
        row_cells = table.rows[r_idx + 1].cells
        # Alternate subtle shading
        row_bg = "FFFFFF" if r_idx % 2 == 0 else "F9FBFC"
        for c_idx, val in enumerate(row_data):
            row_cells[c_idx].text = str(val)
            set_cell_background(row_cells[c_idx], row_bg)
            set_cell_margins(row_cells[c_idx], top=80, bottom=80, left=120, right=120)
            p = row_cells[c_idx].paragraphs[0]
            p.alignment = WD_ALIGN_PARAGRAPH.LEFT
            for r in p.runs:
                r.font.name = "Calibri"
                r.font.size = Pt(9.0)
                r.font.color.rgb = RGBColor(40, 40, 40)
                
    # Column Widths
    if col_widths and len(col_widths) == len(headers):
        for row in table.rows:
            for idx, width in enumerate(col_widths):
                row.cells[idx].width = Inches(width)
                
    doc.add_paragraph().paragraph_format.space_after = Pt(4)
    return table

def add_requirement_box(doc, req_id, title, purpose, pre, steps, expected, failures, priority, criteria):
    """Renders a structured, clean tabular layout for a Functional Requirement."""
    rows = [
        ("Requirement ID", req_id),
        ("Feature Name", title),
        ("Purpose", purpose),
        ("Preconditions", pre),
        ("Processing Steps", steps),
        ("Expected Result", expected),
        ("Alternative / Failure Scenarios", failures),
        ("Priority", priority),
        ("Acceptance Criteria", criteria)
    ]
    
    table = doc.add_table(rows=len(rows), cols=2)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    set_table_borders(table, color="D0D7DE")
    
    col_widths = [1.8, 4.47]
    for r_idx, (label, val) in enumerate(rows):
        row = table.rows[r_idx]
        cell_lbl, cell_val = row.cells[0], row.cells[1]
        cell_lbl.width = Inches(col_widths[0])
        cell_val.width = Inches(col_widths[1])
        
        cell_lbl.text = label
        cell_val.text = val
        
        set_cell_background(cell_lbl, "F3F6F9")
        set_cell_background(cell_val, "FFFFFF")
        set_cell_margins(cell_lbl, top=70, bottom=70, left=100, right=100)
        set_cell_margins(cell_val, top=70, bottom=70, left=100, right=100)
        
        p_lbl = cell_lbl.paragraphs[0]
        p_lbl.runs[0].font.name = "Calibri"
        p_lbl.runs[0].font.size = Pt(9.0)
        p_lbl.runs[0].font.bold = True
        p_lbl.runs[0].font.color.rgb = RGBColor(31, 73, 125)
        
        p_val = cell_val.paragraphs[0]
        p_val.paragraph_format.line_spacing = 1.15
        p_val.runs[0].font.name = "Calibri"
        p_val.runs[0].font.size = Pt(9.0)
        p_val.runs[0].font.color.rgb = RGBColor(35, 35, 35)
        
    doc.add_paragraph().paragraph_format.space_after = Pt(4)

print("Helper definitions successfully configured.")
