# Sử dụng hình ảnh Python rút gọn để tối ưu dung lượng
FROM python:3.11-slim

# Thiết lập thư mục làm việc bên trong container
WORKDIR /app

# Cài đặt các thư viện hệ thống cần thiết cho thư viện Python nếu có
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Sao chép file requirements và tiến hành cài đặt thư viện
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

RUN apt-get update && apt-get install -y git

# Sao chép toàn bộ code dự án vào container
COPY ingestion/ ./ingestion/

# Lệnh chạy script chính khi khởi động container
CMD ["python", "ingestion/Main.py"]