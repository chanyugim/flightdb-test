# 프로모션 이름·할인율·적용 기간의 응답 형식을 정의함.

from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, ConfigDict


class PromotionResponse(BaseModel):
    promotion_id: int
    promotion_name: str
    discount_rate: Decimal
    start_at: datetime
    end_at: datetime

    model_config = ConfigDict(from_attributes=True)
