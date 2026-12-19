-- Run once in Snowsight. Uses an XSMALL warehouse that suspends after 60 seconds.
create warehouse if not exists CAFETAL_WH warehouse_size='XSMALL' auto_suspend=60 auto_resume=true initially_suspended=true;
create database if not exists CAFETAL;
create schema if not exists CAFETAL.RAW;
