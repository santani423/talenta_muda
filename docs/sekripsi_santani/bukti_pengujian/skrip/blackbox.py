"""Uji black box terhadap server uji lokal (http://127.0.0.1:8765, DB talenta_muda_skripsi_uji).

Setiap kasus mencatat: id, kelompok, fitur, skenario, harapan, hasil aktual, status.
Status 'Sesuai' bila hasil aktual sama dengan harapan, 'Tidak Sesuai' bila berbeda.
"""
import datetime
import http.cookiejar
import json
import re
import subprocess
import sys
import urllib.error
import urllib.parse
import urllib.request

BASE = "http://127.0.0.1:8765"
DB = "talenta_muda_skripsi_uji"
OUT = sys.argv[1]
RESULTS = []


def sql(q):
    r = subprocess.run(["mysql", "-h127.0.0.1", "-uroot", DB, "-N", "-B", "-e", q],
                       capture_output=True, text=True, check=True)
    return [line.split("\t") for line in r.stdout.strip().split("\n") if line]


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *a, **k):
        return None


class Client:
    def __init__(self):
        self.jar = http.cookiejar.CookieJar()
        self.op = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(self.jar), NoRedirect)
        self.token = None

    def req(self, method, path, data=None, json_body=None, headers=None):
        h = {"Accept": "text/html,application/json"}
        h.update(headers or {})
        body = None
        if json_body is not None:
            body = json.dumps(json_body).encode()
            h["Content-Type"] = "application/json"
        elif data is not None:
            body = urllib.parse.urlencode(data, doseq=True).encode()
            h["Content-Type"] = "application/x-www-form-urlencoded"
        r = urllib.request.Request(BASE + path, data=body, method=method, headers=h)
        try:
            resp = self.op.open(r, timeout=60)
            status, hdrs, text = resp.status, resp.headers, resp.read()
        except urllib.error.HTTPError as e:
            status, hdrs, text = e.code, e.headers, e.read()
        ctype = hdrs.get("Content-Type", "")
        if "text" in ctype or "json" in ctype or not ctype:
            text = text.decode("utf-8", "replace")
            m = re.search(r'name="csrf-token" content="([^"]+)"', text) or re.search(r'name="_token" value="([^"]+)"', text)
            if m:
                self.token = m.group(1)
        return status, hdrs, text

    def get(self, path, **kw):
        return self.req("GET", path, **kw)

    def post(self, path, data=None, **kw):
        data = dict(data or {})
        if self.token and "_token" not in data and kw.get("json_body") is None:
            data["_token"] = self.token
        return self.req("POST", path, data=data, **kw)

    def flash(self, location_path):
        s, h, t = self.get(location_path)
        m = re.search(r"text:\s*'([^']*)'", t)
        return m.group(1) if m else ""

    def login(self, email, password):
        self.get("/login")
        s, h, t = self.post("/login", {"email": email, "password": password})
        return s, h.get("Location", "")


def case(cid, kelompok, fitur, skenario, harapan, fn):
    try:
        aktual, ok = fn()
    except Exception as e:  # catat kegagalan teknis apa adanya
        aktual, ok = f"Error saat pengujian: {type(e).__name__}: {e}", False
    RESULTS.append({"id": cid, "kelompok": kelompok, "fitur": fitur, "skenario": skenario,
                    "harapan": harapan, "aktual": aktual, "status": "Sesuai" if ok else "Tidak Sesuai"})
    print(f"{cid} {'OK ' if ok else 'BEDA'} {fitur}: {aktual}")


def loc(h):
    l = h.get("Location")
    if not l:
        return "(tanpa redirect)"
    return urllib.parse.urlparse(l).path or "/"


# ---------------------------------------------------------------- A. Autentikasi
def t01():
    s, h, t = Client().get("/login")
    ok = s == 200 and 'name="email"' in t and 'name="password"' in t
    return f"HTTP {s}; form email dan password {'ditemukan' if ok else 'tidak ditemukan'}", ok


def t02():
    c = Client(); s, l = c.login("admin@gmail.com", "123")
    s2, h2, t2 = c.get("/admin")
    return f"HTTP {s} redirect ke {urllib.parse.urlparse(l).path}; GET /admin HTTP {s2}", s == 302 and l.endswith("/admin") and s2 == 200


def t03():
    c = Client(); s, l = c.login("admin@gmail.com", "salah123")
    msg = c.flash("/login")
    return f"redirect ke {urllib.parse.urlparse(l).path}; pesan: '{msg}'", l.endswith("/login") and msg == "Password salah"


def t04():
    c = Client(); s, l = c.login("tidak.terdaftar@example.com", "123")
    msg = c.flash("/login")
    return f"redirect ke {urllib.parse.urlparse(l).path}; pesan: '{msg}'", l.endswith("/login") and msg == "Akun tidak ditemukan"


def t05():
    res = []
    for p in ["/admin", "/guru", "/siswa"]:
        s, h, t = Client().get(p)
        res.append(f"{p}: HTTP {s} -> {loc(h)}")
    ok = all(r.endswith("HTTP 302 -> /") for r in res)
    return "; ".join(res), ok


def t06():
    c = Client(); s, l = c.login("egi.suni@gmail.com", "123")
    s2, h2, t2 = c.get("/guru")
    return f"redirect ke {urllib.parse.urlparse(l).path}; GET /guru HTTP {s2}", l.endswith("/guru") and s2 == 200


def t07():
    c = Client(); s, l = c.login("sampel.aditya.pratama@example.com", "SAMPEL-001")
    s2, h2, t2 = c.get("/siswa")
    return f"redirect ke {urllib.parse.urlparse(l).path}; GET /siswa HTTP {s2}", l.endswith("/siswa") and s2 == 200


def t08():
    c = Client(); c.login("sampel.aditya.pratama@example.com", "SAMPEL-001")
    res = []
    for p in ["/admin", "/guru"]:
        s, h, t = c.get(p)
        res.append(f"{p}: HTTP {s} -> {loc(h)}")
    ok = all("HTTP 302" in r for r in res)
    return "; ".join(res), ok


def t09():
    c = Client(); c.login("sampel.aditya.pratama@example.com", "SAMPEL-001")
    s, h, t = c.get("/logout")
    s2, h2, t2 = c.get("/siswa")
    return f"/logout HTTP {s} -> {loc(h)}; setelah logout GET /siswa HTTP {s2} -> {loc(h2)}", s2 == 302


def t10():
    sql("UPDATE siswa SET is_active=0 WHERE nis='SAMPEL-014'")
    try:
        c = Client(); s, l = c.login("sampel.kevin.hartanto@example.com", "SAMPEL-014")
        msg = c.flash("/login")
    finally:
        sql("UPDATE siswa SET is_active=1 WHERE nis='SAMPEL-014'")
    return f"redirect ke {urllib.parse.urlparse(l).path}; pesan: '{msg}'", l.endswith("/login") and msg == "akun tidak aktif"


# ---------------------------------------------------------------- B. Registrasi
REG = {"nama": "Peserta Uji Registrasi", "gender": "Perempuan", "kelas_id": "1",
       "email": "peserta.uji.registrasi.skripsi.lokal@gmail.com", "password": "rahasia123",
       "tempat_lahir": "Bandung", "tanggal_lahir": "2004-05-06"}


def t11():
    s, h, t = Client().get("/register")
    opsi = re.findall(r'<option value="(\d+)"', t)
    return f"HTTP {s}; {len(opsi)} opsi batch pada form", s == 200 and len(opsi) > 0


def t12():
    c = Client(); c.get("/register")
    s, h, t = c.post("/register", REG)
    row = sql(f"SELECT is_active, role, LEFT(password,4) FROM siswa WHERE email='{REG['email']}'")
    return (f"HTTP {s} -> {loc(h)}; data tersimpan: {'ya' if row else 'tidak'}"
            + (f" (is_active={row[0][0]}, role={row[0][1]}, password ter-hash bcrypt={row[0][2].startswith('$2y$')})" if row else "")), \
        s == 302 and bool(row) and row[0][0] == "1" and row[0][2].startswith("$2y$")


def t13():
    c = Client(); c.get("/register")
    s, h, t = c.post("/register", REG)
    n = sql(f"SELECT COUNT(*) FROM siswa WHERE email='{REG['email']}'")[0][0]
    s2, h2, t2 = c.get(loc(h))
    msgs = [m.strip() for m in re.findall(r'invalid-feedback[^>]*>\s*([^<]+)', t2)]
    return (f"HTTP {s} -> {loc(h)}; jumlah akun dengan email itu tetap {n} (tidak terduplikasi); "
            f"pesan yang tampil di bawah field: {msgs if msgs else 'tidak ada'}"), n == "1" and bool(msgs)


def t14():
    s, h, t = Client().get("/api/kelas")
    d = json.loads(t)
    aktif = {r[0] for r in sql("SELECT id FROM kelas WHERE status='aktif'")}
    ids = {str(x["id"]) for x in d["data"]}
    return f"HTTP {s}; {len(ids)} batch dikirim, sama dengan batch berstatus aktif di DB: {ids == aktif}", s == 200 and ids == aktif


def t15():
    body = dict(REG, email="peserta.uji.api.skripsi.lokal@gmail.com", nama="Peserta Uji API")
    s, h, t = Client().req("POST", "/api/register", json_body=body, headers={"Accept": "application/json"})
    return f"HTTP {s}; respons: {t[:160]}", s == 201


def t16():
    s, h, t = Client().req("POST", "/api/register", json_body={}, headers={"Accept": "application/json"})
    d = json.loads(t)
    fields = sorted(d.get("errors", {}).keys())
    return f"HTTP {s}; field yang ditolak: {', '.join(fields)}; contoh pesan: '{d.get('errors', {}).get('nama', [''])[0]}'", s == 422 and len(fields) == 7


def t17():
    body = dict(REG, email="peserta.uji.api.skripsi.lokal@gmail.com")
    s, h, t = Client().req("POST", "/api/register", json_body=body, headers={"Accept": "application/json"})
    d = json.loads(t)
    pesan = d.get('errors', {}).get('email', [''])[0]
    return f"HTTP {s}; pesan email: '{pesan}'", s == 422 and "sudah terdaftar" in pesan


def t18():
    body = dict(REG, email="peserta.uji.batchfiktif.skripsi.lokal@gmail.com", kelas_id="999")
    s, h, t = Client().req("POST", "/api/register", json_body=body, headers={"Accept": "application/json"})
    row = sql("SELECT kelas_id FROM siswa WHERE email='peserta.uji.batchfiktif.skripsi.lokal@gmail.com'")
    return (f"HTTP {s}; akun {'tersimpan dengan kelas_id ' + row[0][0] if row else 'tidak tersimpan'}"), s == 422


def t19():
    body = dict(REG, email="format-email-salah", nama="X")
    s, h, t = Client().req("POST", "/api/register", json_body=body, headers={"Accept": "application/json"})
    d = json.loads(t)
    return f"HTTP {s}; pesan email: '{d.get('errors', {}).get('email', [''])[0]}'", s == 422


# ---------------------------------------------------------------- C. Admin
def admin():
    c = Client(); c.login("admin@gmail.com", "123"); return c


def t20():
    c = admin(); s, h, t = c.get("/admin/siswa")
    n = t.count("SAMPEL-0")
    return f"HTTP {s}; baris peserta sampel yang tampil: {n}", s == 200 and n >= 14


def t21():
    c = admin(); c.get("/admin/siswa")
    data = {"nis[]": ["UJI-ADM-01"], "nama_siswa[]": ["Peserta Tambahan Admin"], "gender[]": ["Laki - Laki"],
            "kelas_id[]": ["2"], "email[]": ["peserta.tambahan.admin@example.com"]}
    s, h, t = c.post("/admin/tambah_siswa", data)
    row = sql("SELECT nama_siswa, kelas_id, is_active FROM siswa WHERE nis='UJI-ADM-01'")
    return f"HTTP {s} -> {loc(h)}; tersimpan: {row[0] if row else 'tidak'}", bool(row)


def t22():
    c = admin(); s, h, t = c.get("/admin/ekspor_siswa")
    ct = h.get("Content-Type", ""); cd = h.get("Content-Disposition", "")
    return f"HTTP {s}; Content-Type: {ct}; {cd}", s == 200 and "spreadsheet" in ct


def t23():
    c = admin(); s, h, t = c.get("/admin/kelas")
    return f"HTTP {s}; halaman memuat 'Batch 1': {'Batch 1' in t}", s == 200 and "Batch 1" in t


def t24():
    c = admin(); c.get("/admin/kelas")
    before = sql("SELECT status FROM kelas WHERE id=6")[0][0]
    s, h, t = c.post("/admin/kelas/toggleStatus/6", {"_method": "PUT"})
    after = sql("SELECT status FROM kelas WHERE id=6")[0][0]
    s2, h2, t2 = Client().get("/api/kelas")
    ids = [x["id"] for x in json.loads(t2)["data"]]
    return f"HTTP {s}; status batch 6: {before} -> {after}; /api/kelas sekarang: {ids}", before == "aktif" and after == "nonaktif" and 6 not in ids


def t25():
    sql("UPDATE kelas SET status='aktif'")
    g = Client(); g.get("/login")
    s, h, t = g.post("/admin/kelas/toggleStatus/5", {"_method": "PUT"})
    after = sql("SELECT status FROM kelas WHERE id=5")[0][0]
    sql("UPDATE kelas SET status='aktif'")
    return f"tanpa login: HTTP {s} -> {loc(h)}; status batch 5 setelah permintaan: {after}", after == "aktif"


def t26():
    c = admin(); s, h, t = c.get("/admin/mapel")
    return f"HTTP {s}", s == 200


# ---------------------------------------------------------------- D. Guru
def guru():
    c = Client(); c.login("egi.suni@gmail.com", "123"); return c


def t27():
    c = guru(); s, h, t = c.get("/guru/ujian")
    found = sum(1 for p in ["Part 1.1", "Part 2", "Part 5.3"] if p in t)
    return f"HTTP {s}; nama part yang ditemukan: {found}/3", s == 200 and found == 3


def t28():
    c = guru(); s, h, t = c.get("/guru/merge_ujian")
    return f"HTTP {s}; memuat 'Tes Kepribadian': {'Tes Kepribadian' in t}", s == 200 and "Tes Kepribadian" in t


def t29():
    c = guru(); s, h, t = c.get("/guru/laporan_ujian_siswa")
    return f"HTTP {s}; memuat tabel laporan (IQ CFIT): {'IQ CFIT' in t}", s == 200 and "IQ CFIT" in t


def t30():
    s, h, t = Client().get("/api/laporan/siswa?kelas_id=1")
    d = json.loads(t)
    rows = d.get("data", d)
    n = len(rows["data"]) if isinstance(rows, dict) and "data" in rows else (len(rows) if isinstance(rows, list) else -1)
    return f"HTTP {s}; jumlah baris peserta: {n}", s == 200 and n > 0


def t31():
    c = guru(); c.get("/guru/ujian")
    sid = sql("SELECT id FROM siswa WHERE nis='SAMPEL-012'")[0][0]
    before = sql(f"SELECT COUNT(*) FROM pg_siswa WHERE siswa_id={sid} AND kode='part1_1'")[0][0]
    s, h, t = c.get(f"/guru/ujian_reset/part1_1/{sid}")
    after = sql(f"SELECT COUNT(*) FROM pg_siswa WHERE siswa_id={sid} AND kode='part1_1'")[0][0]
    w = sql(f"SELECT IFNULL(waktu_mulai,'NULL'), IFNULL(waktu_berakhir,'NULL'), IFNULL(selesai,'NULL') FROM waktu_ujian WHERE siswa_id={sid} AND kode='part1_1'")
    return f"HTTP {s}; jawaban part1_1: {before} -> {after} baris; waktu_ujian: {w}", after == "0"


def t32():
    c = guru(); sid = sql("SELECT id FROM siswa WHERE nis='SAMPEL-003'")[0][0]
    s, h, t = c.get(f"/guru/hasil_ujian_siswa/merge_ujian_1/{sid}")
    return f"HTTP {s}", s == 200


# ---------------------------------------------------------------- E. Peserta
def peserta():
    c = Client(); c.login("sampel.rangga.wijaya@example.com", "SAMPEL-013"); return c


STATE = {}


def t33():
    c = peserta(); s, h, t = c.get("/siswa")
    return f"HTTP {s}; paket 'Tes Kepribadian' tampil: {'Tes Kepribadian' in t}", s == 200 and "Tes Kepribadian" in t


def t34():
    c = peserta(); STATE["c"] = c
    s, h, t = c.get("/siswa/instruksi/merge_ujian_1")
    sid = sql("SELECT id FROM siswa WHERE nis='SAMPEL-013'")[0][0]; STATE["sid"] = sid
    nw = sql(f"SELECT COUNT(*) FROM waktu_ujian WHERE siswa_id={sid}")[0][0]
    return f"HTTP {s}; halaman instruksi tampil: {'Intruksi' in t or 'instruksi' in t.lower()}; baris waktu_ujian peserta: {nw}", s == 200


def t35():
    c = STATE["c"]; sid = STATE["sid"]
    s, h, t = c.get("/siswa/ujian/merge_ujian_1")
    n = sql(f"SELECT COUNT(*) FROM pg_siswa WHERE siswa_id={sid} AND kode='part1_1'")[0][0]
    soal = sql("SELECT COUNT(*) FROM detail_ujian WHERE kode='part1_1'")[0][0]
    return f"HTTP {s}; lembar jawaban dibuat: {n} baris (soal part1_1 = {soal})", s == 200 and n == soal


def t36():
    c = STATE["c"]; sid = STATE["sid"]
    now = datetime.datetime.now().strftime("%Y-%m-%dT%H:%M:%S.000")
    s, h, t = c.req("POST", "/siswa/ujian/simulasi-finish", json_body={"kode_ujian": "part1_1", "time": now},
                    headers={"X-CSRF-TOKEN": c.token, "Accept": "application/json"})
    w = sql(f"SELECT waktu_mulai, waktu_berakhir FROM waktu_ujian WHERE siswa_id={sid} AND kode='part1_1'")[0]
    fmt = "%Y-%m-%d %H:%M:%S"
    durasi = (datetime.datetime.strptime(w[1][:19], fmt) - datetime.datetime.strptime(w[0][:19], fmt)).total_seconds() / 60
    STATE["w"] = w
    return f"HTTP {s}; waktu_mulai={w[0]}; waktu_berakhir={w[1]}; selisih {durasi:.0f} menit (ujian.jam=1, menit=30)", s == 200 and durasi == 90


def t37():
    c = STATE["c"]; sid = STATE["sid"]
    later = (datetime.datetime.now() + datetime.timedelta(minutes=30)).strftime("%Y-%m-%dT%H:%M:%S.000")
    s, h, t = c.req("POST", "/siswa/ujian/simulasi-finish", json_body={"kode_ujian": "part1_1", "time": later},
                    headers={"X-CSRF-TOKEN": c.token, "Accept": "application/json"})
    w = sql(f"SELECT waktu_mulai, waktu_berakhir FROM waktu_ujian WHERE siswa_id={sid} AND kode='part1_1'")[0]
    return f"HTTP {s}; waktu_berakhir sebelum={STATE['w'][1]}, sesudah={w[1]}", s == 200 and w == STATE["w"]


def t38():
    c = STATE["c"]; sid = STATE["sid"]
    rows = sql(f"SELECT p.id, p.detail_ujian_id, d.jawaban FROM pg_siswa p JOIN detail_ujian d ON d.id=p.detail_ujian_id WHERE p.siswa_id={sid} AND p.kode='part1_1' ORDER BY p.id LIMIT 2")
    (id1, d1, k1), (id2, d2, k2) = rows
    salah = "F" if k2.upper() != "F" else "E"
    c.post("/siswa/simpan_pg", {"idDetail": d1, "id_pg": id1, "jawaban": k1})
    s, h, t = c.post("/siswa/simpan_pg", {"idDetail": d2, "id_pg": id2, "jawaban": salah})
    r = sql(f"SELECT id, jawaban, benar FROM pg_siswa WHERE id IN ({id1},{id2}) ORDER BY id")
    return f"HTTP {s}; jawaban benar tersimpan {r[0][1:]} ; jawaban salah tersimpan {r[1][1:]} (format [jawaban, benar])", r[0][2] == "1" and r[1][2] == "0"


def t39():
    c = STATE["c"]; sid = STATE["sid"]
    data = {"kode": "part1_1", "kode_merge_ujian": "merge_ujian_1"}
    s, h, t = c.post("/siswa/ujian", data)
    sel = sql(f"SELECT selesai FROM waktu_ujian WHERE siswa_id={sid} AND kode='part1_1'")[0][0]
    s2, h2, t2 = c.get(loc(h))
    nxt = "Part 1.2" in t2 or "part1_2" in t2 or loc(h2).startswith("/siswa/ujian_visual")
    return f"HTTP {s} -> {loc(h)}; waktu_ujian.selesai={sel}; langkah berikutnya mengarah ke Part 1.2: {nxt}", sel == "1" and nxt


def t40():
    c = STATE["c"]
    victim = sql("SELECT p.id, p.jawaban, IFNULL(p.benar,'NULL') FROM pg_siswa p JOIN siswa s ON s.id=p.siswa_id WHERE s.nis='SAMPEL-001' AND p.kode='part2' ORDER BY p.id LIMIT 1")[0]
    d = sql(f"SELECT detail_ujian_id FROM pg_siswa WHERE id={victim[0]}")[0][0]
    c.get("/siswa")
    c.post("/siswa/simpan_pg", {"idDetail": d, "id_pg": victim[0], "jawaban": "x"})
    after = sql(f"SELECT jawaban FROM pg_siswa WHERE id={victim[0]}")[0][0]
    sql(f"UPDATE pg_siswa SET jawaban='{victim[1]}', benar={victim[2]} WHERE id={victim[0]}")
    return f"jawaban milik peserta lain sebelum='{victim[1]}', sesudah permintaan='{after}' (dipulihkan setelah uji)", after == victim[1]


def t41():
    s, h, t = Client().get("/api/laporan/siswa/1/semua-nilai")
    return f"tanpa login: HTTP {s}; data nilai peserta dikirim: {'skor_iq' in t}", s in (401, 403)


def t43():
    c = admin(); s, h, t = c.get("/admin/siswa")
    s2, h2, t2 = c.get("/admin/ekspor_siswa")
    return f"setelah ada peserta dengan kelas_id 999: GET /admin/siswa HTTP {s}; GET /admin/ekspor_siswa HTTP {s2}", s == 200 and s2 == 200


def t42():
    c = Client(); c.get("/login")
    s, h, t = c.post("/login", {"email": "admin@gmail.com", "password": "123", "_token": "token-palsu"})
    return f"token CSRF salah: HTTP {s}", s == 419


for i, fn in enumerate([
    ("A", "Halaman login", "Membuka /login", "Form email dan password tampil", t01),
    ("A", "Login admin", "Email admin dan password benar", "Masuk ke dashboard admin (/admin)", t02),
    ("A", "Login", "Email benar, password salah", "Kembali ke /login dengan pesan 'Password salah'", t03),
    ("A", "Login", "Email tidak terdaftar", "Kembali ke /login dengan pesan 'Akun tidak ditemukan'", t04),
    ("A", "Hak akses", "Membuka /admin, /guru, /siswa tanpa login", "Dialihkan ke halaman awal (/)", t05),
    ("A", "Login user (guru)", "Email dan password user benar", "Masuk ke dashboard user (/guru)", t06),
    ("A", "Login peserta", "Email peserta dan password benar", "Masuk ke dashboard peserta (/siswa)", t07),
    ("A", "Hak akses", "Peserta membuka /admin dan /guru", "Akses ditolak (dialihkan)", t08),
    ("A", "Logout", "Peserta logout lalu membuka /siswa", "Session dihapus; /siswa dialihkan", t09),
    ("A", "Login", "Akun peserta berstatus nonaktif", "Ditolak dengan pesan 'akun tidak aktif'", t10),
    ("B", "Registrasi web", "Membuka /register", "Form tampil dengan pilihan batch aktif", t11),
    ("B", "Registrasi web", "Mengisi semua field dengan data valid", "Akun tersimpan, aktif, password ter-hash; dialihkan ke /login", t12),
    ("B", "Registrasi web", "Mendaftar dengan email yang sudah dipakai", "Ditolak dengan pesan email sudah terdaftar", t13),
    ("B", "API daftar batch", "GET /api/kelas", "JSON berisi batch berstatus aktif saja", t14),
    ("B", "API registrasi", "POST /api/register data valid", "HTTP 201", t15),
    ("B", "API registrasi", "POST /api/register tanpa isi", "HTTP 422 dengan pesan untuk 7 field", t16),
    ("B", "API registrasi", "POST /api/register email terdaftar", "HTTP 422", t17),
    ("B", "API registrasi", "POST /api/register format email salah", "HTTP 422", t19),
    ("C", "Kelola peserta", "Admin membuka daftar peserta", "Daftar peserta tampil", t20),
    ("C", "Kelola peserta", "Admin menambah satu peserta", "Data peserta tersimpan", t21),
    ("C", "Ekspor peserta", "Admin mengunduh ekspor peserta", "File Excel (.xlsx) terunduh", t22),
    ("C", "Kelola batch", "Admin membuka halaman batch", "Daftar batch tampil", t23),
    ("C", "Kelola batch", "Admin menonaktifkan batch 6", "Status menjadi nonaktif dan batch hilang dari /api/kelas", t24),
    ("C", "Hak akses", "Mengubah status batch tanpa login", "Ditolak; status tidak berubah", t25),
    ("C", "Kelola psikotes", "Admin membuka halaman psikotes (mapel)", "Halaman tampil", t26),
    ("D", "Kelola tes", "User membuka daftar tes", "Part 1.1 s.d. Part 5.3 tampil", t27),
    ("D", "Merge tes", "User membuka daftar merge tes", "Paket 'Tes Kepribadian' tampil", t28),
    ("D", "Laporan", "User membuka halaman laporan", "Tabel laporan tampil", t29),
    ("D", "API laporan", "GET /api/laporan/siswa?kelas_id=1", "JSON daftar peserta batch 1", t30),
    ("D", "Reset tes", "User mereset Part 1.1 milik seorang peserta", "Jawaban part itu terhapus dan waktu dikosongkan", t31),
    ("D", "Hasil tes peserta", "User membuka hasil tes seorang peserta", "Halaman hasil tampil", t32),
    ("E", "Dashboard peserta", "Peserta yang belum mulai membuka dashboard", "Paket tes tampil", t33),
    ("E", "Instruksi tes", "Peserta membuka instruksi paket tes", "Halaman instruksi/simulasi Part 1.1 tampil", t34),
    ("E", "Lembar soal", "Peserta membuka soal Part 1.1", "Lembar jawaban dibuat sebanyak jumlah soal", t35),
    ("E", "Timer", "Halaman soal mengirim waktu mulai", "waktu_berakhir = waktu_mulai + durasi part (90 menit)", t36),
    ("E", "Timer", "Waktu mulai dikirim ulang 30 menit kemudian", "waktu_berakhir tidak berubah", t37),
    ("E", "Simpan jawaban", "Peserta menyimpan satu jawaban benar dan satu salah", "Kolom benar bernilai 1 dan 0", t38),
    ("E", "Selesai part", "Peserta mengirim Part 1.1", "Part ditandai selesai; peserta diarahkan ke Part 1.2", t39),
    ("F", "Keamanan", "Peserta mengirim simpan_pg dengan id jawaban milik peserta lain", "Ditolak; jawaban peserta lain tidak berubah", t40),
    ("F", "Keamanan", "Membuka /api/laporan/siswa/1/semua-nilai tanpa login", "Ditolak (401/403)", t41),
    ("F", "Keamanan", "Login dengan token CSRF palsu", "Ditolak (HTTP 419)", t42),
    ("F", "Validasi data", "POST /api/register dengan kelas_id yang tidak ada (999)", "HTTP 422 (batch harus valid)", t18),
    ("F", "Validasi data", "Admin membuka daftar dan ekspor peserta setelah kasus sebelumnya", "Halaman tetap tampil (HTTP 200)", t43),
], start=1):
    kel, fitur, sken, harap, f = fn
    case(f"BB-{i:02d}", kel, fitur, sken, harap, f)

json.dump({"dijalankan": datetime.datetime.now().isoformat(timespec="seconds"), "base": BASE, "db": DB,
           "hasil": RESULTS}, open(OUT, "w"), ensure_ascii=False, indent=1)
print("\nSesuai:", sum(r["status"] == "Sesuai" for r in RESULTS), "dari", len(RESULTS))
