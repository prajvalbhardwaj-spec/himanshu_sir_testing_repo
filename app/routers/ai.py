# AI-powered description improvement routes.
import os

from dotenv import load_dotenv
from fastapi import APIRouter, HTTPException, status
from langchain_core.prompts import ChatPromptTemplate
from langchain_openai import ChatOpenAI

from app.schemas import DescriptionImproveRequest, DescriptionImproveResponse

load_dotenv('.env_91575286-810f-40a8-a720-fdae957cd4e9', override=True)

router = APIRouter(prefix="/ai", tags=["ai"])


def _fallback_improve(description: str) -> str:
    cleaned = " ".join(description.strip().split())
    if not cleaned:
        return "Provide a clear, concise description of the task."
    sentence = cleaned[0].upper() + cleaned[1:]
    if sentence[-1] not in {".", "!", "?"}:
        sentence += "."
    return sentence


@router.post("/improve", response_model=DescriptionImproveResponse, status_code=status.HTTP_200_OK)
async def improve_description(
    payload: DescriptionImproveRequest,
) -> DescriptionImproveResponse:
    api_key = os.getenv("OPENAI_API_KEY")
    if not api_key:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="OPENAI_API_KEY is not configured",
        )

    model_name = os.getenv("OPENAI_MODEL", "gpt-3.5-turbo")
    llm = ChatOpenAI(api_key=api_key, model=model_name, temperature=0.3)
    prompt = ChatPromptTemplate.from_messages(
        [
            (
                "system",
                "You rewrite task descriptions to be clear, concise, and actionable.",
            ),
            ("human", "Improve this description:\n{description}"),
        ]
    )

    try:
        result = await (prompt | llm).ainvoke({"description": payload.description})
        improved = result.content.strip()
        if not improved:
            improved = _fallback_improve(payload.description)
    except Exception:
        improved = _fallback_improve(payload.description)

    return DescriptionImproveResponse(original=payload.description, improved=improved)
