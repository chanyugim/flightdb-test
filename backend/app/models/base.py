# 모든 DB 모델이 공유하는 테이블 메타데이터의 기반 클래스임.

from sqlalchemy.orm import DeclarativeBase


class Base(DeclarativeBase):
    pass
