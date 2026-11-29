# 처리 결과를 메시지로 반환할 때 사용하는 공통 응답 형식임.

from pydantic import BaseModel


class MessageResponse(BaseModel):
    message: str
