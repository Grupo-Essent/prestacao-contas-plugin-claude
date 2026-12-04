#!/usr/bin/env python3
"""Gera o manual do plugin EssentJus (DOCX e PDF) sobre a folha timbrada da Essent Jus.

Uso: python3 gerar_manual.py <manual.md> <folha-timbrada.docx> <saida.docx>
"""
import re
import sys
import zipfile
from xml.sax.saxutils import escape

NAVY, PINK, GRAY, TEXT = "0C2D72", "EE2572", "F0F3F4", "1F2A44"
FONT = "Blinker"
BODY_SZ = 21  # meio-pontos: 10,5 pt


def rpr(bold=False, color=TEXT, sz=BODY_SZ, caps=False, spacing=None, underline=False):
    p = [f'<w:rFonts w:ascii="{FONT}" w:hAnsi="{FONT}" w:cs="{FONT}"/>']
    if bold:
        p.append("<w:b/><w:bCs/>")
    if caps:
        p.append("<w:caps/>")
    p.append(f'<w:color w:val="{color}"/>')
    if spacing:
        p.append(f'<w:spacing w:val="{spacing}"/>')
    p.append(f'<w:sz w:val="{sz}"/><w:szCs w:val="{sz}"/>')
    if underline:
        p.append('<w:u w:val="single"/>')
    return "<w:rPr>" + "".join(p) + "</w:rPr>"


def run(text, **kw):
    return f'<w:r>{rpr(**kw)}<w:t xml:space="preserve">{escape(text)}</w:t></w:r>'


class Links:
    def __init__(self):
        self.items = []
        self.images = []  # (rid, caminho, nome_media)

    def add(self, url):
        rid = f"rIdManualLink{len(self.items) + 1}"
        self.items.append((rid, url))
        return rid


def inline(text, links, base_color=TEXT, sz=BODY_SZ, base_bold=False):
    """Converte **negrito**, `código` e [texto](url) em runs."""
    out = []
    pattern = re.compile(r"(\*\*.+?\*\*|`.+?`|\[.+?\]\(.+?\))")
    for part in pattern.split(text):
        if not part:
            continue
        if part.startswith("**"):
            out.append(run(part[2:-2], bold=True, color=NAVY, sz=sz))
        elif part.startswith("`"):
            out.append(run(part[1:-1], bold=True, color=PINK, sz=sz))
        elif part.startswith("["):
            label, url = re.match(r"\[(.+?)\]\((.+?)\)", part).groups()
            rid = links.add(url)
            out.append(f'<w:hyperlink r:id="{rid}">{run(label, color=PINK, sz=sz, underline=True)}</w:hyperlink>')
        else:
            out.append(run(part, color=base_color, sz=sz, bold=base_bold))
    return "".join(out)


def para(content, before=0, after=120, line=276, ind=None, keep_next=False, border_bottom=None, jc=None):
    ppr = [f'<w:spacing w:before="{before}" w:after="{after}" w:line="{line}" w:lineRule="auto"/>']
    if keep_next:
        ppr.insert(0, "<w:keepNext/>")
    if border_bottom:
        ppr.append(f'<w:pBdr><w:bottom w:val="single" w:sz="8" w:space="4" w:color="{border_bottom}"/></w:pBdr>')
    if ind:
        ppr.append(ind)
    if jc:
        ppr.append(f'<w:jc w:val="{jc}"/>')
    return f"<w:p><w:pPr>{''.join(ppr)}</w:pPr>{content}</w:p>"


def cell(content_xml, width, fill=None, header=False):
    shd = f'<w:shd w:val="clear" w:color="auto" w:fill="{fill}"/>' if fill else ""
    return (f'<w:tc><w:tcPr><w:tcW w:w="{width}" w:type="dxa"/>{shd}'
            f'<w:tcMar><w:top w:w="80" w:type="dxa"/><w:bottom w:w="80" w:type="dxa"/>'
            f'<w:left w:w="110" w:type="dxa"/><w:right w:w="110" w:type="dxa"/></w:tcMar></w:tcPr>'
            f"{content_xml}</w:tc>")


def image_para(path, caption, links, base_dir, width_cm=12.5, indent=0):
    import os
    from PIL import Image
    full = os.path.join(base_dir, path)
    w, h = Image.open(full).size
    cx = int(width_cm * 360000)
    cy = int(cx * h / w)
    n = len(links.images) + 1
    rid, media = f"rIdManualImg{n}", f"manual-img{n}{os.path.splitext(path)[1]}"
    links.images.append((rid, full, media))
    drawing = (f'<w:r><w:drawing><wp:inline distT="0" distB="0" distL="0" distR="0">'
               f'<wp:extent cx="{cx}" cy="{cy}"/><wp:docPr id="{900 + n}" name="Imagem {n}" descr="{escape(caption)}"/>'
               f'<wp:cNvGraphicFramePr><a:graphicFrameLocks xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" noChangeAspect="1"/></wp:cNvGraphicFramePr>'
               f'<a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">'
               f'<pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:nvPicPr><pic:cNvPr id="{900 + n}" name="{media}"/><pic:cNvPicPr/></pic:nvPicPr>'
               f'<pic:blipFill><a:blip r:embed="{rid}"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>'
               f'<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="{cx}" cy="{cy}"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom>'
               f'<a:ln w="9525"><a:solidFill><a:srgbClr val="C2CBDC"/></a:solidFill></a:ln></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r>')
    ind = f'<w:ind w:left="{indent}"/>' if indent else None
    return (para(drawing, before=60, after=40, keep_next=True, ind=ind)
            + para(run(caption, color="5A6785", sz=17), after=160, ind=ind))


def print_box(label, desc, links, indent=397, total=8504):
    """Caixa tracejada que reserva o lugar de um print ainda não capturado."""
    w = total - indent
    dash = f'w:val="dashed" w:sz="12" w:space="0" w:color="{PINK}"'
    content = (para(run("ESPAÇO RESERVADO PARA PRINT · " + label, bold=True, color=PINK, sz=17, spacing=6),
                    after=60, line=240, jc="center")
               + para(inline(desc, links, sz=18), after=0, line=252, jc="center"))
    return (f'<w:tbl><w:tblPr><w:tblW w:w="{w}" w:type="dxa"/><w:tblInd w:w="{indent}" w:type="dxa"/>'
            f'<w:tblBorders><w:top {dash}/><w:left {dash}/><w:bottom {dash}/><w:right {dash}/></w:tblBorders>'
            f'<w:tblLayout w:type="fixed"/></w:tblPr><w:tblGrid><w:gridCol w:w="{w}"/></w:tblGrid>'
            f'<w:tr><w:trPr><w:cantSplit/><w:trHeight w:val="1700" w:hRule="atLeast"/></w:trPr>'
            f'<w:tc><w:tcPr><w:tcW w:w="{w}" w:type="dxa"/><w:shd w:val="clear" w:color="auto" w:fill="F0F3F4"/>'
            f'<w:tcMar><w:top w:w="160" w:type="dxa"/><w:bottom w:w="160" w:type="dxa"/>'
            f'<w:left w:w="200" w:type="dxa"/><w:right w:w="200" w:type="dxa"/></w:tcMar><w:vAlign w:val="center"/></w:tcPr>'
            f'{content}</w:tc></w:tr></w:tbl>' + para("", after=80, line=200))


def table(rows, links, total=8504):
    widths = [int(total * 0.45), total - int(total * 0.45)]
    border = f'w:val="single" w:sz="4" w:space="0" w:color="C2CBDC"'
    xml = [f'<w:tbl><w:tblPr><w:tblW w:w="{total}" w:type="dxa"/>'
           f'<w:tblBorders><w:top {border}/><w:bottom {border}/><w:insideH {border}/></w:tblBorders>'
           f'<w:tblLayout w:type="fixed"/><w:tblLook w:val="04A0" w:firstRow="1"/></w:tblPr>'
           f'<w:tblGrid>{"".join(f"<w:gridCol w:w={chr(34)}{w}{chr(34)}/>" for w in widths)}</w:tblGrid>']
    for i, r in enumerate(rows):
        hdr = i == 0
        trpr = "<w:trPr><w:tblHeader/><w:cantSplit/></w:trPr>" if hdr else "<w:trPr><w:cantSplit/></w:trPr>"
        cells = []
        for j, txt in enumerate(r):
            if hdr:
                c = para(run(txt, bold=True, color="FFFFFF", sz=19), after=0, line=252)
                cells.append(cell(c, widths[j], fill=NAVY))
            else:
                c = para(inline(txt, links, sz=19), after=0, line=252)
                cells.append(cell(c, widths[j], fill="FFFFFF"))
        xml.append(f"<w:tr>{trpr}{''.join(cells)}</w:tr>")
    xml.append("</w:tbl>")
    return "".join(xml) + para("", after=60)


def build_body(md, links, base_dir="."):
    lines = md.splitlines()
    out, i, n_title = [], 0, 0
    while i < len(lines):
        ln = lines[i].rstrip()
        if not ln:
            i += 1
            continue
        if ln.startswith("# "):
            out.append(para(run(ln[2:], bold=True, color=NAVY, sz=40), before=0, after=60, line=240, keep_next=True))
            n_title += 1
        elif n_title == 1 and not out[-1:] == [] and i == 2:
            out.append(para(run(ln, color=PINK, sz=20, bold=True), after=240, border_bottom=PINK))
        elif ln.startswith("## "):
            out.append(para(run(ln[3:], bold=True, color=NAVY, sz=24, caps=True, spacing=10),
                            before=280, after=100, keep_next=True))
        elif re.match(r"^\s*> \*\*\[PRINT ", ln):
            label, desc = re.match(r"^\s*> \*\*\[PRINT (.+?)\]\*\* (.*)$", ln).groups()
            if out and "<w:keepNext/>" not in out[-1][:80]:
                out[-1] = out[-1].replace("<w:pPr>", "<w:pPr><w:keepNext/>", 1)  # passo e print na mesma página
            out.append(print_box(label, desc, links, indent=397 if ln.startswith(" ") else 0))
        elif re.match(r"^\s*!\[.*\]\(.+\)$", ln):
            # ![legenda](img/arquivo.png "largura em cm"); recuo de 3 espaços = imagem dentro de um passo
            if ln.startswith(" ") and out and "<w:keepNext/>" not in out[-1][:80]:
                out[-1] = out[-1].replace("<w:pPr>", "<w:pPr><w:keepNext/>", 1)
            cap, path, wcm = re.match(r'^\s*!\[(.*)\]\((\S+)(?: "([\d.]+)")?\)$', ln).groups()
            out.append(image_para(path, cap, links, base_dir, width_cm=float(wcm or 12.5),
                                  indent=397 if ln.startswith(" ") else 0))
        elif ln.startswith("|"):
            rows = []
            while i < len(lines) and lines[i].startswith("|"):
                cells = [c.strip() for c in lines[i].strip().strip("|").split("|")]
                if not all(re.fullmatch(r"-+", c) for c in cells):
                    rows.append(cells)
                i += 1
            out.append(table(rows, links))
            continue
        elif re.match(r"^(\d+)\. ", ln) or ln.startswith("- "):
            m = re.match(r"^(\d+)\. (.*)", ln)
            if m:
                marker, text = f"{m.group(1)}.", m.group(2)
                mk = run(marker + "\t", bold=True, color=PINK)
            else:
                text = ln[2:]
                if text.startswith("[ ] "):
                    text = text[4:]
                    mk = run("☐\t", color=PINK)
                else:
                    mk = run("–\t", bold=True, color=PINK)
            ind = '<w:tabs><w:tab w:val="left" w:pos="397"/></w:tabs><w:ind w:left="397" w:hanging="397"/>'
            out.append(para(mk + inline(text, links), after=80, ind=ind))
        else:
            out.append(para(inline(ln, links), after=140))
        i += 1
    return "".join(out)


def main(md_path, template, out_path):
    md = open(md_path, encoding="utf-8").read()
    links = Links()
    import os
    body = build_body(md, links, os.path.dirname(os.path.abspath(md_path)))
    zin = zipfile.ZipFile(template)
    files = {n: zin.read(n) for n in zin.namelist() if not n.endswith("/")}
    doc = files["word/document.xml"].decode("utf-8")
    start = doc.index("<w:body>") + len("<w:body>")
    sect = doc.rindex("<w:sectPr")
    doc = doc[:start] + body + doc[sect:]
    files["word/document.xml"] = doc.encode("utf-8")
    rels = files["word/_rels/document.xml.rels"].decode("utf-8")
    extra = "".join(
        f'<Relationship Id="{rid}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/hyperlink" '
        f'Target="{escape(url)}" TargetMode="External"/>' for rid, url in links.items)
    for rid, full, media in links.images:
        extra += (f'<Relationship Id="{rid}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" '
                  f'Target="media/{media}"/>')
        files[f"word/media/{media}"] = open(full, "rb").read()
    files["word/_rels/document.xml.rels"] = rels.replace("</Relationships>", extra + "</Relationships>").encode("utf-8")
    ct = files["[Content_Types].xml"].decode("utf-8")
    if 'Extension="png"' not in ct:
        ct = ct.replace("<Types ", "<Types ").replace("</Types>", '<Default Extension="png" ContentType="image/png"/></Types>')
        files["[Content_Types].xml"] = ct.encode("utf-8")
    core = files.get("docProps/core.xml")
    if core:
        c = core.decode("utf-8")
        c = re.sub(r"<dc:title>.*?</dc:title>", "", c)
        c = c.replace("</cp:coreProperties>", "<dc:title>Manual do Plugin EssentJus no Claude</dc:title></cp:coreProperties>")
        files["docProps/core.xml"] = c.encode("utf-8")
    with zipfile.ZipFile(out_path, "w", zipfile.ZIP_DEFLATED) as z:
        for n, data in files.items():
            z.writestr(n, data)


if __name__ == "__main__":
    main(*sys.argv[1:4])
