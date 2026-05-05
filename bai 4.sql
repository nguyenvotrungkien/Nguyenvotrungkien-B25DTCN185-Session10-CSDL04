create database task4;
use task4;
CREATE TABLE pharmacy_inventory (
    inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    drug_name VARCHAR(255),
    batch_number VARCHAR(50),
    expiry_date DATE,
    quantity INT
);
create index idx_drug_name on pharmacy_inventory(drug_name);
create index idx_expiry_date on pharmacy_inventory(expiry_date);
create index idx_drug_expiry on pharmacy_inventory(drug_name, expiry_date);
-- lệnh explain này cho thấy hệ thống ưu tiên dùng composite index thay vì 2 index lẻ cơ chế này giống như việc 
-- đối chiếu đồng thời cả 2 điều kiện trên cùng một cây b-tree giúp lọc trực tiếp và lấy dữ liệu ra nhanh
explain select * from pharmacy_inventory 
where drug_name = 'paracetamol' and expiry_date = '2024-12-31';
-- đặt dấu '%' ở đầu chuỗi làm phá vỡ logic sắp xếp của cây b-tree hệ thống không biết bắt đầu dò từ đâu 
-- nên đành phải lật từng hàng dữ liệu từ trên xuống dưới để xem rất dễ gây treo máy nếu dữ liệu lớn
explain select * from pharmacy_inventory 
where drug_name like '%para%';
-- khi em đẩy dấu '%' ra phía sau hệ thống đã biết được chuỗi bắt đầu bằng 'para' 
-- nên nó lại tiếp tục tận dụng được index cơ chế này giúp hệ thống đi thẳng vào nhánh chứa từ khóa tăng tốc độ truy xuất 
explain select * from pharmacy_inventory 
where drug_name like 'para%';
alter table pharmacy_inventory add fulltext(drug_name);
-- giải pháp triệt để là dùng full-text index cơ chế này trích xuất sẵn các 
-- từ vựng thành một danh mục chỉ mục riêng nên khi dùng match() against() tra cứu văn bản sẽ mượt hơn
select * from pharmacy_inventory 
where match(drug_name) against('paracetamol' in natural language mode);