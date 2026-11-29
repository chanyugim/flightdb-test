# 좌석번호·등급·예약 가능 여부를 전달하는 응답 형식임.

from pydantic import BaseModel, ConfigDict


class SeatResponse(BaseModel):
    seat_id: int
    flight_id: int
    seat_no: str
    seat_class: str
    is_available: bool

    model_config = ConfigDict(from_attributes=True)


class SeatListResponse(BaseModel):
    count: int
    seats: list[SeatResponse]
