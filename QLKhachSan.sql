-- =========================================================================
-- BÀI TẬP LỚN: QUẢN LÝ KHÁCH SẠN
-- BAO GỒM: MÔ TẢ DỮ LIỆU, TẠO BẢNG, CHÈN DỮ LIỆU & 20 CÂU LỆNH TRUY VẤN
-- =========================================================================

-- =========================================================================
-- PHẦN 1: MÔ TẢ CÁC BẢNG DỮ LIỆU (DATA DICTIONARY)
-- =========================================================================
-- 1. Bảng NHAN_VIEN: Lưu trữ thông tin hồ sơ của các nhân viên làm việc tại khách sạn.
--    - MA_NV (VARCHAR, PK): Mã định danh duy nhất của nhân viên
--    - HOTEN_NV (NVARCHAR): Họ và tên đầy đủ của nhân viên
--    - CHUC_VU (NVARCHAR): Vị trí công tác (Quản lý, Tiếp tân, Kế toán...)
--    - DIA_CHI (NVARCHAR): Quê quán hoặc địa chỉ thường trú
--    - SO_CMT (VARCHAR, UNIQUE): Số Chứng minh thư / Căn cước công dân

-- 2. Bảng KHACH_HANG: Quản lý thông tin liên lạc và định danh của khách thuê phòng.
--    - MA_KH (VARCHAR, PK): Mã định danh duy nhất của khách hàng
--    - HOTEN_KH (NVARCHAR): Họ và tên khách hàng
--    - SO_CMT (VARCHAR, UNIQUE): Giấy tờ tùy thân để đăng ký lưu trú
--    - SDT (VARCHAR): Số điện thoại liên hệ

-- 3. Bảng DICH_VU: Lưu trữ danh mục các dịch vụ mà khách sạn cung cấp.
--    - MA_DV (VARCHAR, PK): Mã định danh dịch vụ
--    - TEN_DV (NVARCHAR): Tên gọi của dịch vụ (Giặt ủi, Spa, Ăn sáng...)
--    - GIA (DECIMAL): Đơn giá dịch vụ (Điều kiện: >= 0)

-- 4. Bảng PHONG: Quản lý danh sách phòng, phân loại và tình trạng hiện tại.
--    - MA_PHONG (VARCHAR, PK): Số phòng hoặc mã phòng
--    - TEN_PHONG (NVARCHAR): Tên phòng hiển thị
--    - LOAI_PHONG (NVARCHAR): Phân hạng phòng (Standard, Deluxe, Suite...)
--    - GIA (DECIMAL): Giá thuê phòng cơ bản (Điều kiện: >= 0)
--    - TING_TRANG_PHONG (NVARCHAR): Trạng thái (Trống, Đang thuê, Bảo trì...)
--    - MA_NV (VARCHAR, FK): Mã nhân viên chịu trách nhiệm quản lý phòng này

-- 5. Bảng PHIEU_THUE: Ghi nhận thông tin mỗi lần khách hàng check-in nhận phòng.
--    - MA_PT (VARCHAR, PK): Mã phiếu thuê phòng duy nhất
--    - NGAY_DEN (DATE): Ngày khách bắt đầu nhận phòng
--    - NGAY_DI (DATE): Ngày khách trả phòng (Phải >= NGAY_DEN)
--    - MA_PHONG (VARCHAR, FK): Mã phòng được thuê
--    - MA_KH (VARCHAR, FK): Mã khách hàng đứng tên thuê

-- 6. Bảng DANH_GIA: Lưu trữ phản hồi, chấm điểm của khách hàng sau khi lưu trú.
--    - MA_DG (VARCHAR, PK): Mã số lượt đánh giá
--    - DIEM (INT): Điểm số đánh giá (Thang điểm 1 đến 10)
--    - NHAN_XET (NVARCHAR): Lời bình luận, góp ý của khách hàng
--    - MA_PT (VARCHAR, FK): Liên kết đánh giá thuộc về phiếu thuê nào

-- 7. Bảng HOA_DON: Quản lý chứng từ thanh toán tổng hợp (Tiền phòng + Tiền dịch vụ).
--    - MA_HD (VARCHAR, PK): Mã hóa đơn duy nhất
--    - THANH_TOAN_HT (NVARCHAR): Hình thức (Tiền mặt, Thẻ tín dụng, Chuyển khoản)
--    - THUE_VAT (DECIMAL): Phần trăm thuế áp dụng (Mặc định 10%)
--    - NGAY_TAO_HD (DATETIME): Thời điểm xuất hóa đơn
--    - MA_PT (VARCHAR, FK, UNIQUE): Mỗi phiếu thuê chỉ xuất 1 hóa đơn duy nhất (1-1)
--    - MA_KH (VARCHAR, FK): Khách hàng thực hiện thanh toán
--    - MA_NV (VARCHAR, FK): Nhân viên xuất hóa đơn

-- 8. Bảng CHI_TIET_DICH_VU: Ghi nhận các lần khách gọi dịch vụ phát sinh.
--    - THOI_GIAN (DATETIME, PK): Thời điểm khách gọi dịch vụ
--    - MA_HD (VARCHAR, PK/FK): Hóa đơn sẽ chịu khoản phí này
--    - MA_DV (VARCHAR, PK/FK): Dịch vụ được sử dụng
--    - SO_LUONG (INT): Số lượng gọi (Điều kiện: > 0)
--    - THANH_TIEN (DECIMAL): Tổng tiền = Số lượng * Đơn giá (Điều kiện: >= 0)


-- =========================================================================
-- PHẦN 2: KHỞI TẠO CẤU TRÚC BẢNG (DDL)
-- =========================================================================
-- Xóa bảng cũ nếu tồn tại để tránh lỗi
IF OBJECT_ID('CHI_TIET_DICH_VU', 'U') IS NOT NULL DROP TABLE CHI_TIET_DICH_VU;
IF OBJECT_ID('DANH_GIA', 'U') IS NOT NULL DROP TABLE DANH_GIA;
IF OBJECT_ID('HOA_DON', 'U') IS NOT NULL DROP TABLE HOA_DON;
IF OBJECT_ID('PHIEU_THUE', 'U') IS NOT NULL DROP TABLE PHIEU_THUE;
IF OBJECT_ID('PHONG', 'U') IS NOT NULL DROP TABLE PHONG;
IF OBJECT_ID('DICH_VU', 'U') IS NOT NULL DROP TABLE DICH_VU;
IF OBJECT_ID('KHACH_HANG', 'U') IS NOT NULL DROP TABLE KHACH_HANG;
IF OBJECT_ID('NHAN_VIEN', 'U') IS NOT NULL DROP TABLE NHAN_VIEN;
GO

CREATE TABLE NHAN_VIEN (
    MA_NV VARCHAR(20) PRIMARY KEY,
    HOTEN_NV NVARCHAR(100) NOT NULL,
    CHUC_VU NVARCHAR(50),
    DIA_CHI NVARCHAR(200),
    SO_CMT VARCHAR(20) UNIQUE NOT NULL
);

CREATE TABLE KHACH_HANG (
    MA_KH VARCHAR(20) PRIMARY KEY,
    HOTEN_KH NVARCHAR(100) NOT NULL,
    SO_CMT VARCHAR(20) UNIQUE NOT NULL,
    SDT VARCHAR(15)
);

CREATE TABLE DICH_VU (
    MA_DV VARCHAR(20) PRIMARY KEY,
    TEN_DV NVARCHAR(100) NOT NULL,
    GIA DECIMAL(18, 2) CHECK (GIA >= 0)
);

CREATE TABLE PHONG (
    MA_PHONG VARCHAR(20) PRIMARY KEY,
    TEN_PHONG NVARCHAR(50) NOT NULL,
    LOAI_PHONG NVARCHAR(50),
    GIA DECIMAL(18, 2) CHECK (GIA >= 0),
    TING_TRANG_PHONG NVARCHAR(50) DEFAULT N'Trống',
    MA_NV VARCHAR(20),
    FOREIGN KEY (MA_NV) REFERENCES NHAN_VIEN(MA_NV)
);

CREATE TABLE PHIEU_THUE (
    MA_PT VARCHAR(20) PRIMARY KEY,
    NGAY_DEN DATE NOT NULL,
    NGAY_DI DATE,
    MA_PHONG VARCHAR(20),
    MA_KH VARCHAR(20),
    CONSTRAINT CHK_Ngay_Thue CHECK (NGAY_DI >= NGAY_DEN),
    FOREIGN KEY (MA_PHONG) REFERENCES PHONG(MA_PHONG),
    FOREIGN KEY (MA_KH) REFERENCES KHACH_HANG(MA_KH)
);

CREATE TABLE DANH_GIA (
    MA_DG VARCHAR(20) PRIMARY KEY,
    DIEM INT CHECK (DIEM BETWEEN 1 AND 10),
    NHAN_XET NVARCHAR(255),
    MA_PT VARCHAR(20),
    FOREIGN KEY (MA_PT) REFERENCES PHIEU_THUE(MA_PT)
);

CREATE TABLE HOA_DON (
    MA_HD VARCHAR(20) PRIMARY KEY,
    THANH_TOAN_HT NVARCHAR(50) DEFAULT N'Tiền mặt',
    THUE_VAT DECIMAL(5, 2) DEFAULT 10.0,
    NGAY_TAO_HD DATETIME DEFAULT GETDATE(),
    MA_PT VARCHAR(20) UNIQUE NOT NULL,
    MA_KH VARCHAR(20) NOT NULL,
    MA_NV VARCHAR(20) NOT NULL,
    FOREIGN KEY (MA_PT) REFERENCES PHIEU_THUE(MA_PT),
    FOREIGN KEY (MA_KH) REFERENCES KHACH_HANG(MA_KH),
    FOREIGN KEY (MA_NV) REFERENCES NHAN_VIEN(MA_NV)
);

CREATE TABLE CHI_TIET_DICH_VU (
    THOI_GIAN DATETIME,
    MA_HD VARCHAR(20),
    MA_DV VARCHAR(20),
    SO_LUONG INT CHECK (SO_LUONG > 0),
    THANH_TIEN DECIMAL(18, 2) CHECK (THANH_TIEN >= 0),
    PRIMARY KEY (MA_HD, MA_DV, THOI_GIAN),
    FOREIGN KEY (MA_HD) REFERENCES HOA_DON(MA_HD),
    FOREIGN KEY (MA_DV) REFERENCES DICH_VU(MA_DV)
);
GO


-- =========================================================================
-- PHẦN 3: DỮ LIỆU MẪU (DML - 20 DÒNG MỖI BẢNG)
-- =========================================================================

-- NHAN_VIEN
INSERT INTO NHAN_VIEN VALUES ('NV001', N'Nguyễn Văn An', N'Quản lý', N'Hà Nội', '001090000001');
INSERT INTO NHAN_VIEN VALUES ('NV002', N'Trần Thị Bình', N'Tiếp tân', N'Hà Nam', '001090000002');
INSERT INTO NHAN_VIEN VALUES ('NV003', N'Lê Minh Tuấn', N'Kế toán', N'Bắc Ninh', '001090000003');
INSERT INTO NHAN_VIEN VALUES ('NV004', N'Phạm Quang Dũng', N'Phục vụ', N'Hà Nội', '001090000004');
INSERT INTO NHAN_VIEN VALUES ('NV005', N'Hoàng Thanh Trà', N'Tiếp tân', N'Hưng Yên', '001090000005');
INSERT INTO NHAN_VIEN VALUES ('NV006', N'Vũ Văn Tiến', N'Bảo vệ', N'Hà Nội', '001090000006');
INSERT INTO NHAN_VIEN VALUES ('NV007', N'Đinh Tuấn Vũ', N'Quản lý', N'Thanh Hóa', '001090000007');
INSERT INTO NHAN_VIEN VALUES ('NV008', N'Ngô Thị Lan', N'Tiếp tân', N'Nghệ An', '001090000008');
INSERT INTO NHAN_VIEN VALUES ('NV009', N'Đỗ Minh Sơn', N'Phục vụ', N'Hà Nội', '001090000009');
INSERT INTO NHAN_VIEN VALUES ('NV010', N'Hồ Quốc Đạt', N'Kỹ thuật', N'Hà Nam', '001090000010');
INSERT INTO NHAN_VIEN VALUES ('NV011', N'Bùi Xuân Huấn', N'Bảo vệ', N'Yên Bái', '001090000011');
INSERT INTO NHAN_VIEN VALUES ('NV012', N'Mai Phương Thảo', N'Tiếp tân', N'Nam Định', '001090000012');
INSERT INTO NHAN_VIEN VALUES ('NV013', N'Chu Thanh Tùng', N'Phục vụ', N'Hải Phòng', '001090000013');
INSERT INTO NHAN_VIEN VALUES ('NV014', N'Trương Cảnh', N'Kế toán', N'Thái Bình', '001090000014');
INSERT INTO NHAN_VIEN VALUES ('NV015', N'Lý Tự Trọng', N'Phục vụ', N'Nghệ An', '001090000015');
INSERT INTO NHAN_VIEN VALUES ('NV016', N'Đào Ngọc Hân', N'Tiếp tân', N'Hà Nội', '001090000016');
INSERT INTO NHAN_VIEN VALUES ('NV017', N'Cao Xuân Phát', N'Bảo vệ', N'Hà Tĩnh', '001090000017');
INSERT INTO NHAN_VIEN VALUES ('NV018', N'Đặng Lê Nguyên', N'Quản lý', N'Đắk Lắk', '001090000018');
INSERT INTO NHAN_VIEN VALUES ('NV019', N'Lương Tuấn Kiệt', N'Phục vụ', N'Vĩnh Phúc', '001090000019');
INSERT INTO NHAN_VIEN VALUES ('NV020', N'Trịnh Xuân Lộc', N'Kỹ thuật', N'Hà Nội', '001090000020');

-- KHACH_HANG
INSERT INTO KHACH_HANG VALUES ('KH001', N'Trương Lệ Mai', '098765000001', '0901000001');
INSERT INTO KHACH_HANG VALUES ('KH002', N'Lý Quốc Thắng', '098765000002', '0901000002');
INSERT INTO KHACH_HANG VALUES ('KH003', N'Vương Đình Mẫn', '098765000003', '0901000003');
INSERT INTO KHACH_HANG VALUES ('KH004', N'Trịnh Công Lộc', '098765000004', '0901000004');
INSERT INTO KHACH_HANG VALUES ('KH005', N'Bùi Thị Xuân', '098765000005', '0901000005');
INSERT INTO KHACH_HANG VALUES ('KH006', N'Lâm Minh Ngọc', '098765000006', '0901000006');
INSERT INTO KHACH_HANG VALUES ('KH007', N'Tôn Thất Bách', '098765000007', '0901000007');
INSERT INTO KHACH_HANG VALUES ('KH008', N'Phan Thanh Giản', '098765000008', '0901000008');
INSERT INTO KHACH_HANG VALUES ('KH009', N'Đào Trọng Tấn', '098765000009', '0901000009');
INSERT INTO KHACH_HANG VALUES ('KH010', N'Cao Bích Hằng', '098765000010', '0901000010');
INSERT INTO KHACH_HANG VALUES ('KH011', N'Nguyễn Trọng Tài', '098765000011', '0901000011');
INSERT INTO KHACH_HANG VALUES ('KH012', N'Mai Phương Thúy', '098765000012', '0901000012');
INSERT INTO KHACH_HANG VALUES ('KH013', N'Đặng Văn Lâm', '098765000013', '0901000013');
INSERT INTO KHACH_HANG VALUES ('KH014', N'Thái Tuấn', '098765000014', '0901000014');
INSERT INTO KHACH_HANG VALUES ('KH015', N'Lương Thanh Tâm', '098765000015', '0901000015');
INSERT INTO KHACH_HANG VALUES ('KH016', N'Trần Quốc Hùng', '098765000016', '0901000016');
INSERT INTO KHACH_HANG VALUES ('KH017', N'Lê Quang Hải', '098765000017', '0901000017');
INSERT INTO KHACH_HANG VALUES ('KH018', N'Bùi Tiến Dũng', '098765000018', '0901000018');
INSERT INTO KHACH_HANG VALUES ('KH019', N'Phạm Băng Băng', '098765000019', '0901000019');
INSERT INTO KHACH_HANG VALUES ('KH020', N'Triệu Lệ Dĩnh', '098765000020', '0901000020');

-- DICH_VU
INSERT INTO DICH_VU VALUES ('DV001', N'Giặt ủi', 50000);
INSERT INTO DICH_VU VALUES ('DV002', N'Buffet sáng', 150000);
INSERT INTO DICH_VU VALUES ('DV003', N'Thuê xe máy', 200000);
INSERT INTO DICH_VU VALUES ('DV004', N'Spa & Massage', 500000);
INSERT INTO DICH_VU VALUES ('DV005', N'Đưa đón sân bay', 300000);
INSERT INTO DICH_VU VALUES ('DV006', N'Mini Bar', 100000);
INSERT INTO DICH_VU VALUES ('DV007', N'Giữ trẻ', 120000);
INSERT INTO DICH_VU VALUES ('DV008', N'Tổ chức tiệc', 2000000);
INSERT INTO DICH_VU VALUES ('DV009', N'Hát Karaoke', 300000);
INSERT INTO DICH_VU VALUES ('DV010', N'Phòng Gym', 50000);
INSERT INTO DICH_VU VALUES ('DV011', N'Hồ bơi nước nóng', 80000);
INSERT INTO DICH_VU VALUES ('DV012', N'Thuê xe ô tô', 800000);
INSERT INTO DICH_VU VALUES ('DV013', N'Gọi món tại phòng', 250000);
INSERT INTO DICH_VU VALUES ('DV014', N'Giặt sấy tốc hành', 100000);
INSERT INTO DICH_VU VALUES ('DV015', N'Tour du lịch', 1500000);
INSERT INTO DICH_VU VALUES ('DV016', N'Thuê laptop', 150000);
INSERT INTO DICH_VU VALUES ('DV017', N'Phòng họp', 1000000);
INSERT INTO DICH_VU VALUES ('DV018', N'Trang trí phòng', 300000);
INSERT INTO DICH_VU VALUES ('DV019', N'Rượu vang', 700000);
INSERT INTO DICH_VU VALUES ('DV020', N'Đánh giày', 30000);

-- PHONG
INSERT INTO PHONG VALUES ('P101', N'Phòng 101', N'Standard', 500000, N'Trống', 'NV001');
INSERT INTO PHONG VALUES ('P102', N'Phòng 102', N'Standard', 500000, N'Đang thuê', 'NV001');
INSERT INTO PHONG VALUES ('P103', N'Phòng 103', N'Standard', 500000, N'Trống', 'NV002');
INSERT INTO PHONG VALUES ('P104', N'Phòng 104', N'Standard', 500000, N'Bảo trì', 'NV002');
INSERT INTO PHONG VALUES ('P201', N'Phòng 201', N'Superior', 700000, N'Trống', 'NV007');
INSERT INTO PHONG VALUES ('P202', N'Phòng 202', N'Superior', 700000, N'Đang thuê', 'NV007');
INSERT INTO PHONG VALUES ('P203', N'Phòng 203', N'Superior', 700000, N'Trống', 'NV008');
INSERT INTO PHONG VALUES ('P204', N'Phòng 204', N'Superior', 700000, N'Trống', 'NV008');
INSERT INTO PHONG VALUES ('P301', N'Phòng 301', N'Deluxe', 1000000, N'Trống', 'NV018');
INSERT INTO PHONG VALUES ('P302', N'Phòng 302', N'Deluxe', 1000000, N'Đang thuê', 'NV018');
INSERT INTO PHONG VALUES ('P303', N'Phòng 303', N'Deluxe', 1000000, N'Trống', 'NV018');
INSERT INTO PHONG VALUES ('P304', N'Phòng 304', N'Deluxe', 1000000, N'Bảo trì', 'NV018');
INSERT INTO PHONG VALUES ('P401', N'Phòng 401', N'Suite', 2000000, N'Trống', 'NV018');
INSERT INTO PHONG VALUES ('P402', N'Phòng 402', N'Suite', 2000000, N'Đang thuê', 'NV018');
INSERT INTO PHONG VALUES ('P403', N'Phòng 403', N'Suite', 2000000, N'Trống', 'NV018');
INSERT INTO PHONG VALUES ('P404', N'Phòng 404', N'Suite', 2000000, N'Trống', 'NV018');
INSERT INTO PHONG VALUES ('P501', N'Phòng 501', N'President', 5000000, N'Trống', 'NV001');
INSERT INTO PHONG VALUES ('P502', N'Phòng 502', N'Standard', 500000, N'Đang thuê', 'NV002');
INSERT INTO PHONG VALUES ('P503', N'Phòng 503', N'Superior', 700000, N'Trống', 'NV007');
INSERT INTO PHONG VALUES ('P504', N'Phòng 504', N'Deluxe', 1000000, N'Trống', 'NV018');

-- PHIEU_THUE
INSERT INTO PHIEU_THUE VALUES ('PT001', '2024-01-01', '2024-01-03', 'P101', 'KH001');
INSERT INTO PHIEU_THUE VALUES ('PT002', '2024-01-02', '2024-01-05', 'P201', 'KH002');
INSERT INTO PHIEU_THUE VALUES ('PT003', '2024-01-05', '2024-01-06', 'P301', 'KH003');
INSERT INTO PHIEU_THUE VALUES ('PT004', '2024-01-10', '2024-01-12', 'P401', 'KH004');
INSERT INTO PHIEU_THUE VALUES ('PT005', '2024-01-11', '2024-01-15', 'P501', 'KH005');
INSERT INTO PHIEU_THUE VALUES ('PT006', '2024-01-15', '2024-01-20', 'P102', 'KH006');
INSERT INTO PHIEU_THUE VALUES ('PT007', '2024-01-18', '2024-01-19', 'P202', 'KH007');
INSERT INTO PHIEU_THUE VALUES ('PT008', '2024-01-20', '2024-01-22', 'P302', 'KH008');
INSERT INTO PHIEU_THUE VALUES ('PT009', '2024-01-21', '2024-01-25', 'P402', 'KH009');
INSERT INTO PHIEU_THUE VALUES ('PT010', '2024-01-25', '2024-01-26', 'P502', 'KH010');
INSERT INTO PHIEU_THUE VALUES ('PT011', '2024-02-01', '2024-02-03', 'P103', 'KH011');
INSERT INTO PHIEU_THUE VALUES ('PT012', '2024-02-05', '2024-02-07', 'P203', 'KH012');
INSERT INTO PHIEU_THUE VALUES ('PT013', '2024-02-10', '2024-02-12', 'P303', 'KH013');
INSERT INTO PHIEU_THUE VALUES ('PT014', '2024-02-15', '2024-02-16', 'P403', 'KH014');
INSERT INTO PHIEU_THUE VALUES ('PT015', '2024-02-20', '2024-02-25', 'P503', 'KH015');
INSERT INTO PHIEU_THUE VALUES ('PT016', '2024-03-01', '2024-03-02', 'P104', 'KH016');
INSERT INTO PHIEU_THUE VALUES ('PT017', '2024-03-05', '2024-03-10', 'P204', 'KH017');
INSERT INTO PHIEU_THUE VALUES ('PT018', '2024-03-12', '2024-03-15', 'P304', 'KH018');
INSERT INTO PHIEU_THUE VALUES ('PT019', '2024-03-20', '2024-03-21', 'P404', 'KH019');
INSERT INTO PHIEU_THUE VALUES ('PT020', '2024-03-25', '2024-03-30', 'P504', 'KH020');

-- DANH_GIA
INSERT INTO DANH_GIA VALUES ('DG001', 10, N'Phòng rất sạch sẽ, dịch vụ tốt.', 'PT001');
INSERT INTO DANH_GIA VALUES ('DG002', 9, N'Nhân viên thân thiện, đồ ăn sáng ngon.', 'PT002');
INSERT INTO DANH_GIA VALUES ('DG003', 8, N'Vị trí đẹp, nhưng wifi hơi yếu.', 'PT003');
INSERT INTO DANH_GIA VALUES ('DG004', 10, N'Trải nghiệm tuyệt vời, sẽ quay lại.', 'PT004');
INSERT INTO DANH_GIA VALUES ('DG005', 7, N'Giá hơi cao so với tiện nghi.', 'PT005');
INSERT INTO DANH_GIA VALUES ('DG006', 9, N'Phòng Suite rất đẳng cấp.', 'PT006');
INSERT INTO DANH_GIA VALUES ('DG007', 8, N'Thủ tục nhận phòng nhanh gọn.', 'PT007');
INSERT INTO DANH_GIA VALUES ('DG008', 6, N'Tiếng ồn từ phòng bên cạnh hơi lớn.', 'PT008');
INSERT INTO DANH_GIA VALUES ('DG009', 10, N'Hồ bơi nước nóng rất thích.', 'PT009');
INSERT INTO DANH_GIA VALUES ('DG010', 9, N'Dịch vụ spa chuyên nghiệp.', 'PT010');
INSERT INTO DANH_GIA VALUES ('DG011', 8, N'Phòng tắm sạch nhưng hơi nhỏ.', 'PT011');
INSERT INTO DANH_GIA VALUES ('DG012', 10, N'Khách sạn tốt nhất khu vực.', 'PT012');
INSERT INTO DANH_GIA VALUES ('DG013', 7, N'Điều hòa hơi kêu to.', 'PT013');
INSERT INTO DANH_GIA VALUES ('DG014', 9, N'Cảnh view thành phố rất đẹp.', 'PT014');
INSERT INTO DANH_GIA VALUES ('DG015', 10, N'Gia đình tôi rất hài lòng.', 'PT015');
INSERT INTO DANH_GIA VALUES ('DG016', 8, N'Gần các điểm tham quan.', 'PT016');
INSERT INTO DANH_GIA VALUES ('DG017', 5, N'Dịch vụ phòng gọi hơi lâu.', 'PT017');
INSERT INTO DANH_GIA VALUES ('DG018', 9, N'Đồ dùng trong phòng đầy đủ.', 'PT018');
INSERT INTO DANH_GIA VALUES ('DG019', 10, N'Sẽ giới thiệu cho bạn bè.', 'PT019');
INSERT INTO DANH_GIA VALUES ('DG020', 8, N'Tạm ổn trong tầm giá.', 'PT020');

-- HOA_DON
INSERT INTO HOA_DON VALUES ('HD001', N'Tiền mặt', 10.0, '2024-01-03', 'PT001', 'KH001', 'NV002');
INSERT INTO HOA_DON VALUES ('HD002', N'Chuyển khoản', 10.0, '2024-01-05', 'PT002', 'KH002', 'NV002');
INSERT INTO HOA_DON VALUES ('HD003', N'Thẻ tín dụng', 10.0, '2024-01-06', 'PT003', 'KH003', 'NV005');
INSERT INTO HOA_DON VALUES ('HD004', N'Tiền mặt', 10.0, '2024-01-12', 'PT004', 'KH004', 'NV005');
INSERT INTO HOA_DON VALUES ('HD005', N'Chuyển khoản', 10.0, '2024-01-15', 'PT005', 'KH005', 'NV008');
INSERT INTO HOA_DON VALUES ('HD006', N'Tiền mặt', 10.0, '2024-01-20', 'PT006', 'KH006', 'NV008');
INSERT INTO HOA_DON VALUES ('HD007', N'Thẻ tín dụng', 10.0, '2024-01-19', 'PT007', 'KH007', 'NV012');
INSERT INTO HOA_DON VALUES ('HD008', N'Tiền mặt', 10.0, '2024-01-22', 'PT008', 'KH008', 'NV012');
INSERT INTO HOA_DON VALUES ('HD009', N'Chuyển khoản', 10.0, '2024-01-25', 'PT009', 'KH009', 'NV016');
INSERT INTO HOA_DON VALUES ('HD010', N'Tiền mặt', 10.0, '2024-01-26', 'PT010', 'KH010', 'NV016');
INSERT INTO HOA_DON VALUES ('HD011', N'Tiền mặt', 10.0, '2024-02-03', 'PT011', 'KH011', 'NV002');
INSERT INTO HOA_DON VALUES ('HD012', N'Chuyển khoản', 10.0, '2024-02-07', 'PT012', 'KH012', 'NV005');
INSERT INTO HOA_DON VALUES ('HD013', N'Thẻ tín dụng', 10.0, '2024-02-12', 'PT013', 'KH013', 'NV008');
INSERT INTO HOA_DON VALUES ('HD014', N'Tiền mặt', 10.0, '2024-02-16', 'PT014', 'KH014', 'NV012');
INSERT INTO HOA_DON VALUES ('HD015', N'Tiền mặt', 10.0, '2024-02-25', 'PT015', 'KH015', 'NV016');
INSERT INTO HOA_DON VALUES ('HD016', N'Chuyển khoản', 10.0, '2024-03-02', 'PT016', 'KH016', 'NV002');
INSERT INTO HOA_DON VALUES ('HD017', N'Thẻ tín dụng', 10.0, '2024-03-10', 'PT017', 'KH017', 'NV005');
INSERT INTO HOA_DON VALUES ('HD018', N'Tiền mặt', 10.0, '2024-03-15', 'PT018', 'KH018', 'NV008');
INSERT INTO HOA_DON VALUES ('HD019', N'Tiền mặt', 10.0, '2024-03-21', 'PT019', 'KH019', 'NV012');
INSERT INTO HOA_DON VALUES ('HD020', N'Chuyển khoản', 10.0, '2024-03-30', 'PT020', 'KH020', 'NV016');

-- CHI_TIET_DICH_VU
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-01-02 08:00:00', 'HD001', 'DV001', 2, 100000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-01-03 19:30:00', 'HD002', 'DV004', 1, 500000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-01-05 20:00:00', 'HD003', 'DV006', 3, 300000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-01-11 07:00:00', 'HD004', 'DV002', 2, 300000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-01-13 14:00:00', 'HD005', 'DV005', 1, 300000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-01-16 09:00:00', 'HD006', 'DV001', 1, 50000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-01-18 21:00:00', 'HD007', 'DV009', 2, 600000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-01-21 15:00:00', 'HD008', 'DV004', 1, 500000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-01-23 10:00:00', 'HD009', 'DV013', 1, 250000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-01-25 08:30:00', 'HD010', 'DV010', 1, 50000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-02-02 10:00:00', 'HD011', 'DV003', 1, 200000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-02-06 18:00:00', 'HD012', 'DV008', 1, 2000000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-02-11 07:30:00', 'HD013', 'DV002', 1, 150000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-02-15 22:00:00', 'HD014', 'DV006', 4, 400000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-02-22 08:00:00', 'HD015', 'DV011', 2, 160000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-03-01 13:00:00', 'HD016', 'DV007', 1, 120000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-03-08 09:00:00', 'HD017', 'DV012', 1, 800000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-03-14 10:00:00', 'HD018', 'DV014', 2, 200000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-03-20 19:00:00', 'HD019', 'DV019', 1, 700000);
INSERT INTO CHI_TIET_DICH_VU VALUES ('2024-03-28 16:00:00', 'HD020', 'DV015', 1, 1500000);
GO


-- =========================================================================
-- PHẦN 4: 20 CÂU LỆNH TRUY VẤN SQL BÁM SÁT YÊU CẦU ĐỀ BÀI
-- =========================================================================

-- -------------------------------------------------------------------------
-- I. 02 lệnh gồm select có điều kiện trên một bảng
-- -------------------------------------------------------------------------
-- Câu 1: Liệt kê các phòng loại 'Suite' đang có trạng thái 'Trống' để chào khách VIP.
SELECT MA_PHONG, TEN_PHONG, GIA 
FROM PHONG 
WHERE LOAI_PHONG = 'Suite' AND TING_TRANG_PHONG = N'Trống';

-- Câu 2: Lấy danh sách các đánh giá có điểm số từ 8 trở lên để đưa lên trang web khách sạn.
SELECT MA_DG, DIEM, NHAN_XET 
FROM DANH_GIA 
WHERE DIEM >= 8;

-- -------------------------------------------------------------------------
-- II. 03 lệnh gồm select có điều kiện trên hai bảng
-- -------------------------------------------------------------------------
-- Câu 3: Xem danh sách phòng và họ tên nhân viên quản lý phòng đó (đang cần bảo trì).
SELECT P.TEN_PHONG, NV.HOTEN_NV 
FROM PHONG P 
JOIN NHAN_VIEN NV ON P.MA_NV = NV.MA_NV 
WHERE P.TING_TRANG_PHONG = N'Bảo trì';

-- Câu 4: Tìm những lời nhận xét (Đánh giá) của khách hàng thuê phòng có mã 'PT001'.
SELECT PT.MA_PHONG, DG.DIEM, DG.NHAN_XET 
FROM PHIEU_THUE PT 
JOIN DANH_GIA DG ON PT.MA_PT = DG.MA_PT 
WHERE PT.MA_PT = 'PT001';

-- Câu 5: Lấy danh sách chi tiết các dịch vụ (Tên DV, Số lượng) nằm trong hóa đơn 'HD005'.
SELECT DV.TEN_DV, CT.SO_LUONG, CT.THANH_TIEN 
FROM CHI_TIET_DICH_VU CT 
JOIN DICH_VU DV ON CT.MA_DV = DV.MA_DV 
WHERE CT.MA_HD = 'HD005';

-- -------------------------------------------------------------------------
-- III. 02 câu lệnh gồm select có where và group by
-- -------------------------------------------------------------------------
-- Câu 6: Đếm số lượng phòng theo từng loại phòng đang có trên hệ thống, giá trên 500k.
SELECT LOAI_PHONG, COUNT(MA_PHONG) AS SoLuongPhong 
FROM PHONG 
WHERE GIA > 500000 
GROUP BY LOAI_PHONG;

-- Câu 7: Tính tổng doanh thu từ chi tiết dịch vụ theo từng mã hóa đơn xuất trong năm 2024.
SELECT MA_HD, SUM(THANH_TIEN) AS TongTienDichVu 
FROM CHI_TIET_DICH_VU 
WHERE YEAR(THOI_GIAN) = 2024 
GROUP BY MA_HD;

-- -------------------------------------------------------------------------
-- IV. 03 câu lệnh gồm select có where, group by, having
-- -------------------------------------------------------------------------
-- Câu 8: Thống kê các nhân viên đã lập từ 2 hóa đơn trở lên bằng hình thức 'Tiền mặt'.
SELECT MA_NV, COUNT(MA_HD) AS SoHoaDonLap 
FROM HOA_DON 
WHERE THANH_TOAN_HT = N'Tiền mặt' 
GROUP BY MA_NV 
HAVING COUNT(MA_HD) >= 2;

-- Câu 9: Thống kê các điểm số đánh giá có số lượng phản hồi từ 2 lượt trở lên.
SELECT DIEM, COUNT(MA_DG) AS SoLuotDanhGia 
FROM DANH_GIA 
WHERE NHAN_XET IS NOT NULL 
GROUP BY DIEM 
HAVING COUNT(MA_DG) >= 2;

-- Câu 10: Tìm các dịch vụ mang lại doanh thu lớn hơn 500,000 VNĐ, có số lượng >= 2.
SELECT MA_DV, SUM(THANH_TIEN) AS DoanhThu 
FROM CHI_TIET_DICH_VU 
WHERE SO_LUONG >= 2 
GROUP BY MA_DV 
HAVING SUM(THANH_TIEN) > 500000;

-- -------------------------------------------------------------------------
-- V. 02 câu lệnh gồm select có where, group by, having và order by
-- -------------------------------------------------------------------------
-- Câu 11: Phân tích khách hàng thuê phòng >= 2 lần trong năm 2024, sắp xếp lượt thuê giảm dần.
SELECT MA_KH, COUNT(MA_PT) AS SoLuotThue 
FROM PHIEU_THUE 
WHERE YEAR(NGAY_DEN) = 2024 
GROUP BY MA_KH 
HAVING COUNT(MA_PT) >= 2 
ORDER BY SoLuotThue DESC;

-- Câu 12: Tính tổng tiền hóa đơn do nhân viên lập, hóa đơn > 1 triệu, sắp xếp doanh thu tăng dần.
SELECT HD.MA_NV, SUM(CT.THANH_TIEN) AS TongTien 
FROM HOA_DON HD 
JOIN CHI_TIET_DICH_VU CT ON HD.MA_HD = CT.MA_HD 
WHERE YEAR(HD.NGAY_TAO_HD) = 2024 
GROUP BY HD.MA_NV 
HAVING SUM(CT.THANH_TIEN) > 1000000 
ORDER BY TongTien ASC;

-- -------------------------------------------------------------------------
-- VI. 02 câu lệnh gồm select có where, group by, having và truy vấn con
-- -------------------------------------------------------------------------
-- Câu 13: Tìm dịch vụ có tổng doanh thu lớn hơn mức trung bình của tất cả các lần sử dụng dịch vụ.
SELECT MA_DV, SUM(THANH_TIEN) AS DoanhThu 
FROM CHI_TIET_DICH_VU 
WHERE SO_LUONG > 0 
GROUP BY MA_DV 
HAVING SUM(THANH_TIEN) > (
    SELECT AVG(THANH_TIEN) FROM CHI_TIET_DICH_VU
);

-- Câu 14: Thống kê số hóa đơn do nhân viên 'Tiếp tân' lập, yêu cầu lập >= 2 hóa đơn.
SELECT MA_NV, COUNT(MA_HD) AS SoHoaDon 
FROM HOA_DON 
WHERE MA_NV IN (
    SELECT MA_NV FROM NHAN_VIEN WHERE CHUC_VU = N'Tiếp tân'
) 
GROUP BY MA_NV 
HAVING COUNT(MA_HD) >= 2;

-- -------------------------------------------------------------------------
-- VII. 02 câu câu lệnh insert có điều kiện
-- -------------------------------------------------------------------------
-- Tạo bảng trước để chứa dữ liệu
IF OBJECT_ID('DANH_GIA_TOT', 'U') IS NOT NULL DROP TABLE DANH_GIA_TOT;
CREATE TABLE DANH_GIA_TOT (MA_DG VARCHAR(20), DIEM INT, NHAN_XET NVARCHAR(255), MA_PT VARCHAR(20));

-- Câu 15: Sao lưu các đánh giá xuất sắc (Điểm >= 9) sang bảng DANH_GIA_TOT.
INSERT INTO DANH_GIA_TOT (MA_DG, DIEM, NHAN_XET, MA_PT)
SELECT MA_DG, DIEM, NHAN_XET, MA_PT 
FROM DANH_GIA 
WHERE DIEM >= 9;

-- Tạo bảng trước để chứa dữ liệu
IF OBJECT_ID('PHONG_VIP', 'U') IS NOT NULL DROP TABLE PHONG_VIP;
CREATE TABLE PHONG_VIP (MA_PHONG VARCHAR(20), TEN_PHONG NVARCHAR(50), LOAI_PHONG NVARCHAR(50), GIA DECIMAL(18, 2));

-- Câu 16: Lọc các phòng VIP (President, Suite) chuyển dữ liệu sang bảng PHONG_VIP.
INSERT INTO PHONG_VIP (MA_PHONG, TEN_PHONG, LOAI_PHONG, GIA)
SELECT MA_PHONG, TEN_PHONG, LOAI_PHONG, GIA 
FROM PHONG 
WHERE LOAI_PHONG IN ('President', 'Suite');

-- -------------------------------------------------------------------------
-- VIII. 02 câu lệnh update có điều kiện
-- -------------------------------------------------------------------------
-- Câu 17: Tăng giá 10% đối với các phòng hạng 'Suite' đang ở trạng thái 'Trống'.
UPDATE PHONG 
SET GIA = GIA * 1.10 
WHERE LOAI_PHONG = 'Suite' AND TING_TRANG_PHONG = N'Trống';

-- Câu 18: Giảm thuế VAT xuống còn 8% cho các hóa đơn thanh toán bằng 'Chuyển khoản'.
UPDATE HOA_DON 
SET THUE_VAT = 8.0 
WHERE THANH_TOAN_HT = N'Chuyển khoản';

-- -------------------------------------------------------------------------
-- IX. 02 câu lệnh delete có điều kiện
-- -------------------------------------------------------------------------
-- Câu 19: Xóa các lượt đánh giá bị xem là "spam" (Điểm < 4 VÀ không nhận xét).
DELETE FROM DANH_GIA 
WHERE DIEM < 4 AND (NHAN_XET IS NULL OR NHAN_XET = '');

-- Câu 20: Xóa các chi tiết dịch vụ bị nhập lỗi (Số lượng = 0).
DELETE FROM CHI_TIET_DICH_VU 
WHERE SO_LUONG = 0;

-------------------------------------------------------------

----------------
WITH doanh_thu_phong AS (
    SELECT 
        p.MA_PHONG,
        SUM(ct.THANH_TIEN) AS DOANH_THU
    FROM PHONG p
    JOIN PHIEU_THUE pt ON p.MA_PHONG = pt.MA_PHONG
    JOIN HOA_DON hd ON pt.MA_PT = hd.MA_PT
    JOIN CHI_TIET_DICH_VU ct ON hd.MA_HD = ct.MA_HD
    GROUP BY p.MA_PHONG
),
xep_hang AS (
    SELECT *,
           DENSE_RANK() OVER (ORDER BY DOANH_THU DESC) AS rnk
    FROM doanh_thu_phong
)
SELECT *
FROM xep_hang
WHERE rnk <= 3;
----
