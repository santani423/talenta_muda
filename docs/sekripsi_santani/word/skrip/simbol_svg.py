"""Ikon simbol untuk Daftar Simbol (SVG), sama gayanya dengan diagram skripsi.

Pemakaian: python3 simbol_svg.py <folder_keluaran>
"""
import os
import sys

W, H = 120, 56
HEAD = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}" '
        'font-family="Times New Roman, Times, serif" font-size="11">'
        '<defs><marker id="a" viewBox="0 0 10 10" refX="10" refY="5" markerWidth="8" markerHeight="8" orient="auto">'
        '<path d="M0,0 L10,5 L0,10 z" fill="#000"/></marker>'
        '<marker id="o" viewBox="0 0 10 10" refX="10" refY="5" markerWidth="9" markerHeight="9" orient="auto">'
        '<path d="M0,0 L10,5 L0,10" fill="none" stroke="#000" stroke-width="1.2"/></marker></defs>'
        '<rect width="100%" height="100%" fill="#fff"/>')
S = 'stroke="#000" stroke-width="1.4" fill="#fff"'

SYM = {
    "actor": '<circle cx="60" cy="10" r="6" ' + S + '/><line x1="60" y1="16" x2="60" y2="36" stroke="#000" stroke-width="1.4"/>'
             '<line x1="48" y1="23" x2="72" y2="23" stroke="#000" stroke-width="1.4"/>'
             '<line x1="60" y1="36" x2="50" y2="50" stroke="#000" stroke-width="1.4"/>'
             '<line x1="60" y1="36" x2="70" y2="50" stroke="#000" stroke-width="1.4"/>',
    "usecase": '<ellipse cx="60" cy="28" rx="48" ry="17" ' + S + '/>',
    "assoc": '<line x1="12" y1="28" x2="108" y2="28" stroke="#000" stroke-width="1.4"/>',
    "boundary": '<rect x="14" y="6" width="92" height="44" ' + S + '/>',
    "initial": '<circle cx="60" cy="28" r="10" fill="#000"/>',
    "activity": '<rect x="18" y="12" width="84" height="32" rx="10" ' + S + '/>',
    "decision": '<polygon points="60,6 96,28 60,50 24,28" ' + S + '/>',
    "merge": '<polygon points="60,14 76,28 60,42 44,28" ' + S + '/>',
    "final": '<circle cx="60" cy="28" r="12" ' + S + '/><circle cx="60" cy="28" r="7" fill="#000"/>',
    "swimlane": '<rect x="14" y="4" width="92" height="48" ' + S + '/><rect x="14" y="4" width="92" height="12" '
                'fill="#ececec" stroke="#000" stroke-width="1.2"/><line x1="60" y1="4" x2="60" y2="52" stroke="#000" '
                'stroke-width="1.2"/>',
    "lifeline": '<rect x="34" y="4" width="52" height="16" ' + S + '/><line x1="60" y1="20" x2="60" y2="54" '
                'stroke="#000" stroke-width="1.2" stroke-dasharray="4 3"/>',
    "message": '<line x1="12" y1="28" x2="108" y2="28" stroke="#000" stroke-width="1.4" marker-end="url(#a)"/>',
    "reply": '<line x1="108" y1="28" x2="12" y2="28" stroke="#000" stroke-width="1.4" stroke-dasharray="5 4" '
             'marker-end="url(#o)"/>',
    "fragment": '<rect x="12" y="6" width="96" height="44" ' + S + '/><path d="M12,6 h30 v9 l-6,6 h-24 z" '
                'fill="#fff" stroke="#000" stroke-width="1.2"/><text x="16" y="17">alt</text>',
    "class": '<rect x="24" y="4" width="72" height="48" ' + S + '/><line x1="24" y1="18" x2="96" y2="18" '
             'stroke="#000" stroke-width="1.2"/><line x1="24" y1="36" x2="96" y2="36" stroke="#000" stroke-width="1.2"/>'
             '<text x="60" y="15" text-anchor="middle" font-weight="bold">Kelas</text>',
    "association": '<line x1="12" y1="28" x2="108" y2="28" stroke="#000" stroke-width="1.4" marker-end="url(#a)"/>'
                   '<text x="14" y="22">1</text><text x="100" y="22">*</text>',
    "dependency": '<line x1="12" y1="28" x2="108" y2="28" stroke="#000" stroke-width="1.4" stroke-dasharray="5 4" '
                  'marker-end="url(#o)"/>',
    "entity": '<rect x="20" y="4" width="80" height="48" ' + S + '/><line x1="20" y1="18" x2="100" y2="18" '
              'stroke="#000" stroke-width="1.2"/><text x="60" y="15" text-anchor="middle">ENTITAS</text>'
              '<text x="26" y="31">id</text><text x="84" y="31">PK</text><text x="26" y="45">kode</text>'
              '<text x="84" y="45">FK</text>',
    "crowsfoot": '<line x1="12" y1="28" x2="108" y2="28" stroke="#000" stroke-width="1.4"/>'
                 '<line x1="20" y1="20" x2="20" y2="36" stroke="#000" stroke-width="1.4"/>'
                 '<line x1="26" y1="20" x2="26" y2="36" stroke="#000" stroke-width="1.4"/>'
                 '<line x1="108" y1="28" x2="96" y2="20" stroke="#000" stroke-width="1.4"/>'
                 '<line x1="108" y1="28" x2="96" y2="36" stroke="#000" stroke-width="1.4"/>'
                 '<circle cx="88" cy="28" r="4" ' + S + '/>',
    "logical": '<line x1="12" y1="28" x2="108" y2="28" stroke="#000" stroke-width="1.4" stroke-dasharray="6 4"/>',
    "terminal": '<rect x="18" y="14" width="84" height="28" rx="14" ' + S + '/>',
    "process": '<rect x="18" y="12" width="84" height="32" ' + S + '/>',
    "io": '<polygon points="30,12 102,12 90,44 18,44" ' + S + '/>',
    "flow": '<line x1="12" y1="28" x2="108" y2="28" stroke="#000" stroke-width="1.4" marker-end="url(#a)"/>',
}

if __name__ == "__main__":
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    for k, body in SYM.items():
        open(os.path.join(out, f"sym_{k}.svg"), "w", encoding="utf-8").write(HEAD + body + "</svg>")
    print("OK", len(SYM), "simbol")
