import streamlit as st
import pandas as pd
from db_connection import get_connection

conn = get_connection()

st.title("Sales Analytics Dashboard")

query = "SELECT * FROM orders;"
df = pd.read_sql(query, conn)

st.write("Orders Data")
st.dataframe(df)