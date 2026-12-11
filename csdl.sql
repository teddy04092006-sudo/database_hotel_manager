CREATE DATABASE QuanLyDiemTruongDaiHoc;
GO
USE QuanLyDiemTruongDaiHoc;
GO

CREATE TABLE Khoa (
    MaKhoa varchar(10) PRIMARY KEY,
    TenKhoa nvarchar(200),
    TenTiengAnh varchar(200),
    DiaChi nvarchar(50),
    DienThoai varchar(15),
    Email varchar(50),
    Website ntext
);

CREATE TABLE BoMon (
    MaBoMon varchar(10) PRIMARY KEY,
    TenBoMon nvarchar(200),
    TenTiengAnh varchar(200),
    MaKhoa varchar(10),
    TruongBoMon varchar(10),
    DiaChi nvarchar(50),
    DienThoai varchar(15),
    Email varchar(50)
);

CREATE TABLE GiangVien (
    MaGiangVien varchar(10) PRIMARY KEY,
    HoDem nvarchar(35),
    Ten nvarchar(35),
    MaBoMon varchar(10),
    NgaySinh date,
    GioiTinh bit,
    HocHam nvarchar(20),
    HocVi nvarchar(20),
    ChucDanh nvarchar(20),
    DienThoai varchar(15),
    Email varchar(50)
);

CREATE TABLE ChuongTrinhDaoTao (
    MaCTDT varchar(25) PRIMARY KEY,
    TenCTDT nvarchar(200),
    TenCTDTTiengAnh varchar(200),
    MaKhoa varchar(10),
    NganhApDung nvarchar(200),
    KhoaHocApDung varchar(10)
);

CREATE TABLE Lop (
    MaLop varchar(25) PRIMARY KEY,
    TenLop nvarchar(200),
    MaKhoa varchar(10),
    KhoaHoc varchar(10)
);

CREATE TABLE SinhVien (
    MaSinhVien varchar(10) PRIMARY KEY,
    HoDem nvarchar(35),
    Ten nvarchar(35),
    MaCTDT varchar(25),
    MaLop varchar(25),
    NgaySinh date,
    GioiTinh bit,
    DiaChi nvarchar(250),
    DienThoai varchar(15),
    Email varchar(50)
);

CREATE TABLE HocPhan (
    MaHocPhan varchar(25) PRIMARY KEY,
    TenHocPhan nvarchar(200),
    TenTiengAnh varchar(200),
    MaBoMon varchar(10),
    SoTinChi int,
    TrongSoDiemQuaTrinh float,
    TrongSoDiemThiKTHP float
);

CREATE TABLE HocPhanTienQuyet (
    MaHocPhan varchar(25),
    MaHocPhanTienQuyet varchar(25),
    RangBuoc bit,
    PRIMARY KEY (MaHocPhan, MaHocPhanTienQuyet)
);

CREATE TABLE CTDT_HocPhan (
    MaCTDT varchar(25),
    MaHocPhan varchar(25),
    KyHoc int,
    PRIMARY KEY (MaCTDT, MaHocPhan)
);

CREATE TABLE LopHocPhan (
    MaHocPhan varchar(25),
    MaLopHocPhan varchar(25),
    TenLopHocPhan nvarchar(200),
    MaGiangVien varchar(10),
    NamHoc varchar(20),
    HocKy int,
    DotHoc int,
    PRIMARY KEY (MaHocPhan, MaLopHocPhan)
);

CREATE TABLE LopHocPhan_SinhVien (
    MaHocPhan varchar(25),
    MaLopHocPhan varchar(25),
    MaSinhVien varchar(10),
    DiemQuaTrinh float,
    DiemThiKTHP float,
    DiemTKHP float,
    DiemHeChu varchar(10),
    DiemHe4 float,
    LanHoc int,
    PRIMARY KEY (MaHocPhan, MaLopHocPhan, MaSinhVien)
);

ALTER TABLE BoMon ADD CONSTRAINT FK_BoMon_Khoa FOREIGN KEY (MaKhoa) REFERENCES Khoa(MaKhoa);
ALTER TABLE BoMon ADD CONSTRAINT FK_BoMon_GiangVien FOREIGN KEY (TruongBoMon) REFERENCES GiangVien(MaGiangVien);

ALTER TABLE GiangVien ADD CONSTRAINT FK_GiangVien_BoMon FOREIGN KEY (MaBoMon) REFERENCES BoMon(MaBoMon);

ALTER TABLE ChuongTrinhDaoTao ADD CONSTRAINT FK_CTDT_Khoa FOREIGN KEY (MaKhoa) REFERENCES Khoa(MaKhoa);

ALTER TABLE Lop ADD CONSTRAINT FK_Lop_Khoa FOREIGN KEY (MaKhoa) REFERENCES Khoa(MaKhoa);

ALTER TABLE SinhVien ADD CONSTRAINT FK_SinhVien_CTDT FOREIGN KEY (MaCTDT) REFERENCES ChuongTrinhDaoTao(MaCTDT);
ALTER TABLE SinhVien ADD CONSTRAINT FK_SinhVien_Lop FOREIGN KEY (MaLop) REFERENCES Lop(MaLop);

ALTER TABLE HocPhan ADD CONSTRAINT FK_HocPhan_BoMon FOREIGN KEY (MaBoMon) REFERENCES BoMon(MaBoMon);

ALTER TABLE HocPhanTienQuyet ADD CONSTRAINT FK_HPTQ_HocPhan FOREIGN KEY (MaHocPhan) REFERENCES HocPhan(MaHocPhan);
ALTER TABLE HocPhanTienQuyet ADD CONSTRAINT FK_HPTQ_HocPhan_TQ FOREIGN KEY (MaHocPhanTienQuyet) REFERENCES HocPhan(MaHocPhan);

ALTER TABLE CTDT_HocPhan ADD CONSTRAINT FK_CTDTHP_CTDT FOREIGN KEY (MaCTDT) REFERENCES ChuongTrinhDaoTao(MaCTDT);
ALTER TABLE CTDT_HocPhan ADD CONSTRAINT FK_CTDTHP_HocPhan FOREIGN KEY (MaHocPhan) REFERENCES HocPhan(MaHocPhan);

ALTER TABLE LopHocPhan ADD CONSTRAINT FK_LopHocPhan_HocPhan FOREIGN KEY (MaHocPhan) REFERENCES HocPhan(MaHocPhan);
ALTER TABLE LopHocPhan ADD CONSTRAINT FK_LopHocPhan_GiangVien FOREIGN KEY (MaGiangVien) REFERENCES GiangVien(MaGiangVien);

ALTER TABLE LopHocPhan_SinhVien ADD CONSTRAINT FK_LHPSV_LopHocPhan FOREIGN KEY (MaHocPhan, MaLopHocPhan) REFERENCES LopHocPhan(MaHocPhan, MaLopHocPhan);
ALTER TABLE LopHocPhan_SinhVien ADD CONSTRAINT FK_LHPSV_SinhVien FOREIGN KEY (MaSinhVien) REFERENCES SinhVien(MaSinhVien);