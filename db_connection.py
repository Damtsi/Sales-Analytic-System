import psycopg2

def get_connection():
    conn = psycopg2.connect(
        dbname='"Sales Analytic System"',  # important
        user="postgres",
        password="Ddamtsi087**",
        host="localhost",
        port="5432"
    )
    return conn