# 관리자 첫 화면에 필요한 회원·항공편·예약·문의 건수를 조회함.

from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.models.flight import Flight
from app.models.inquiry import Inquiry
from app.models.member_account import MemberAccount
from app.models.reservation import Reservation


def get_summary(db: Session):
    # 각 테이블의 집계를 하위 쿼리로 묶어 한 번에 조회함.
    stmt = select(
        select(func.count())
        .select_from(MemberAccount)
        .scalar_subquery()
        .label("members"),
        select(func.count()).select_from(Flight).scalar_subquery().label("flights"),
        select(func.count())
        .select_from(Reservation)
        .where(Reservation.reservation_status == "확정")
        .scalar_subquery()
        .label("confirmed_reservations"),
        select(func.count())
        .select_from(Inquiry)
        .where(Inquiry.reply_status == "답변대기")
        .scalar_subquery()
        .label("pending_inquiries"),
    )
    return dict(db.execute(stmt).mappings().one())
