# AI-powered utilities for improving descriptions.
import os

from dotenv import load_dotenv
from fastapi import APIRouter, HTTPException, status
from langchain_core.prompts import ChatPromptTemplate
from langchain_openai import ChatOpenAI

from app.schemas import DescriptionImproveRequest, DescriptionImproveResponse

load_dotenv('.env_8a3d45ce-8c68-4c6f-9d35-ed7dac2b0d71', override=True)

router = APIRouter(prefix="/ai", tags=["ai"])


@router.post("/improve-description", response_model=DescriptionImproveResponse)
async def improve_description(payload: DescriptionImproveRequest) -> DescriptionImproveResponse:
    api_key = os.getenv("OPENAI_API_KEY")
    if not api_key:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="OPENAI_API_KEY not configured",
        )

    model_name = os.getenv("OPENAI_MODEL", "gpt-4o-mini")
    prompt = ChatPromptTemplate.from_messages(
        [
            (
                "system",
                "You improve task descriptions for clarity, professionalism, and completeness. "
                "Return only the improved description.",
            ),
            ("user", "{description}"),
        ]
    )
    llm = ChatOpenAI(api_key=api_key, model=model_name, temperature=0.4)
    chain = prompt | llm
    result = await chain.ainvoke({"description": payload.description})
    improved = result.content.strip()

    return DescriptionImproveResponse(
        original_description=payload.description,
        improved_description=improved,
    )
