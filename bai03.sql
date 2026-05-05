-- 1. THIẾT KẾ I/O & LUỒNG XỬ LÝ (BACKEND LOGIC)
-- Dữ liệu đầu vào (Input):
--   - min_trust_score (Integer): Điểm tín nhiệm tối thiểu lấy từ cấu hình Admin.
--   - restaurant_location (Point/Coords): Tọa độ quán ăn để tính distance_km.
-- Logic kiểm tra và chặn bẫy dữ liệu tại tầng Backend:
--   - Nhận tham số min_trust_score từ hệ thống cấu hình.
--   - Kiểm tra điều kiện: Nếu min_trust_score < 0, hệ thống sẽ tự động gán lại giá trị mặc định là 0 hoặc 80 (theo nghiệp vụ).
--   - Nếu min_trust_score không phải là số hợp lệ, ném ngoại lệ (Exception) và không thực thi truy vấn SQL để tránh lỗi hệ thống.
--   - Chỉ khi giá trị đã được làm sạch (Sanitized) và đảm bảo >= 0, tham số mới được truyền vào câu lệnh SQL bên dưới.


-- 2. TRIỂN KHAI CÂU LỆNH SQL (MYSQL)

-- Truy xuất danh sách tài xế thỏa mãn điều kiện phối hợp
SELECT 
    driver_id, 
    driver_name, 
    status, 
    trust_score, 
    distance_km
FROM Drivers
-- Lọc điều kiện tầng 1: Trạng thái phải sẵn sàng để nhận đơn
WHERE status = 'AVAILABLE'
-- Lọc điều kiện tầng 2: Điểm tín nhiệm phải đạt ngưỡng quy định (đã qua kiểm tra Backend)
-- Ở đây sử dụng tham số truyền vào, ví dụ là 80
AND trust_score >= 80
-- Sắp xếp đa tầng để tối ưu tốc độ giao hàng và chất lượng tài xế:
-- Tầng ưu tiên 1: Tài xế có khoảng cách (distance_km) nhỏ nhất xếp lên đầu (ASC - Mặc định)
-- Tầng ưu tiên 2: Nếu khoảng cách bằng nhau, tài xế có điểm tín nhiệm (trust_score) cao hơn xếp trên (DESC)
ORDER BY distance_km ASC, trust_score DESC;	