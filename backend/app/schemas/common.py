from pydantic import BaseModel


class InsightItem(BaseModel):
    metric: str
    title: str
    text: str
    level: str  # "positive" | "neutral" | "warning"
