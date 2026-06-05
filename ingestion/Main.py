import os
import glob
import pandas as pd
from google.cloud import bigquery
from google.oauth2 import service_account

# 1. Cấu hình các đường dẫn biến môi trường cho Kaggle và GCP
os.environ['KAGGLE_CONFIG_DIR'] = '/app/credentials'
GOOGLE_CREDENTIALS_PATH = '/app/credentials/gcp-key.json'

# Khởi tạo BigQuery Client từ file credentials
credentials = service_account.Credentials.from_service_account_file(GOOGLE_CREDENTIALS_PATH)
client = bigquery.Client(credentials=credentials, project=credentials.project_id)

DATASET_ID = "raw_olist"
DATA_DIR = "/tmp/olist_data"

def download_from_kaggle():
    print("🚀 Bắt đầu tải dữ liệu từ Kaggle...")
    import kaggle
    # Kích hoạt tải bộ dữ liệu Brazilian E-Commerce
    kaggle.api.dataset_download_files('olistbr/brazilian-ecommerce', path=DATA_DIR, unzip=True)
    print("✅ Tải và giải nén thành công!")

def upload_to_bigquery():
    # Tự động tạo Dataset trên BigQuery nếu chưa tồn tại
    dataset_ref = client.dataset(DATASET_ID)
    try:
        client.get_dataset(dataset_ref)
        print(f"📊 Dataset '{DATASET_ID}' đã tồn tại.")
    except Exception:
        dataset = bigquery.Dataset(dataset_ref)
        dataset.location = "US"  # Đặt vùng dữ liệu
        client.create_dataset(dataset)
        print(f"✨ Đã tạo mới Dataset: '{DATASET_ID}'")

    # Tìm tất cả các file .csv trong thư mục đã giải nén
    csv_files = glob.glob(os.path.join(DATA_DIR, "*.csv"))
    
    for file_path in csv_files:
        file_name = os.path.basename(file_path)
        # Chuẩn hóa tên bảng: loại bỏ đuôi .csv, thay dấu gạch ngang bằng gạch dưới, viết thường
        table_name = file_name.replace(".csv", "").replace("-", "_").lower()
        
        # Đọc dữ liệu bằng Pandas dưới dạng String để tránh lỗi parse kiểu dữ liệu ở tầng Raw
        if "reviews" in file_name.lower():
            # Cấu hình đặc biệt cho bảng review để xử lý dấu ngoặc kép bừa bãi
            df = pd.read_csv(
                file_path, 
                dtype=str, 
                quotechar='"', 
                doublequote=True, 
                escapechar='\\', 
                on_bad_lines='skip' # Bỏ qua nếu có dòng nào hỏng cấu trúc nghiêm trọng
            )
        else:
            # Các bảng khác giữ nguyên để chạy nhanh
            df = pd.read_csv(file_path, dtype=str)
        table_ref = dataset_ref.table(table_name)
        
        # Cấu hình job đẩy dữ liệu (Ghi đè nếu chạy lại - WRITE_TRUNCATE)
        job_config = bigquery.LoadJobConfig(
            source_format=bigquery.SourceFormat.PARQUET,  # Thay đổi ở đây
            write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,
            autodetect=True 
        )
        
        print(f"📥 Đang đẩy bảng {table_name} vào BigQuery ({len(df)} dòng)...")
        job = client.load_table_from_dataframe(df, table_ref, job_config=job_config)
        job.result()  # Đợi cho đến khi hoàn thành
        print(f"🏅 Đẩy bảng {table_name} thành công!")

if __name__ == "__main__":
    download_from_kaggle()
    upload_to_bigquery()
    print("🎉 Hoàn thành toàn bộ quy trình Ingestion (Bước 1)!")