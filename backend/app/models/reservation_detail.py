# 예약 하나에 포함된 탑승객과 좌석을 행 단위로 연결함.

from datetime import date

from sqlalchemy import Date, ForeignKeyConstraint, Integer, String, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column

from app.models.base import Base


class ReservationDetail(Base):
    __tablename__ = "reservation_detail"
    __table_args__ = (
        # 취소 후 같은 좌석을 재예약할 수 있도록 예약번호와 좌석의 조합만 고유하게 제한함.
        UniqueConstraint(
            "reservation_no", "seat_id", name="uq_detail_reservation_seat"
        ),
        ForeignKeyConstraint(
            ["reservation_no"],
            ["reservation.reservation_no"],
            name="fk_detail_reservation",
            ondelete="RESTRICT",
            onupdate="RESTRICT",
        ),
        ForeignKeyConstraint(
            ["seat_id"],
            ["seat.seat_id"],
            name="fk_detail_seat",
            ondelete="RESTRICT",
            onupdate="RESTRICT",
        ),
    )

    reservation_detail_id: Mapped[int] = mapped_column(Integer, primary_key=True)
    reservation_no: Mapped[str] = mapped_column(String(20), nullable=False)
    seat_id: Mapped[int] = mapped_column(Integer, nullable=False)
    passenger_name: Mapped[str] = mapped_column(String(30), nullable=False)
    passenger_birth_date: Mapped[date] = mapped_column(Date, nullable=False)
