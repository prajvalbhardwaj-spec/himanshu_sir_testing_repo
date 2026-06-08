# AI utilities for improving project descriptions.
import os

from dotenv import load_dotenv
from fastapi import APIRouter, Depends, HTTPException, status
from langchain_core.output_parsers import StrOutputParser
from langchain_core.prompts import ChatPromptTemplate
from langchain_openai import ChatOpenAI

from app.core.auth import get_current_user
from app.models import User
from app.schemas import DescriptionImproveRequest, DescriptionImproveResponse

load_dotenv('.env_5810a9eb-6d0d-46fa-8ed7-19f0790a623b', override=True)

router = APIRouter(prefix="/ai", tags=["ai"])


@router.post(
    "/improve-description",
    response_model=DescriptionImproveResponse,
    status_code=status.HTTP_200_OK,
)
async def improve_description(
    payload: DescriptionImproveRequest,
    current_user: User = Depends(get_current_user),
) -> DescriptionImproveResponse:
    openai_api_key = os.getenv("OPENAI_API_KEY")
    if not openai_api_key:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="OpenAI API key not configured",
        )

    prompt = ChatPromptTemplate.from_messages(
        [
            (
                "system",
                "You improve project descriptions. Provide a concise, polished description in 3-5 sentences.",
            ),
            (
                "user",
                "Project name: {project_name}\n"
                "Original description: {description}\n"
                "Goals: {goals}\n"
                "Target audience: {target_audience}\n"
                "Tone: {tone}\n"
                "Return only the improved description.",
            ),
        ]
    )
    llm = ChatOpenAI(
        model=os.getenv("OPENAI_MODEL", "gpt-3.5-turbo"),
        temperature=0.4,
        api_key=openai_api_key,
    )
    chain = prompt | llm | StrOutputParser()
    improved = await chain.ainvoke(
        {
            "project_name": payload.project_name or "",
            "description": payload.description,
            "goals": payload.goals or "",
            "target_audience": payload.target_audience or "",
            "tone": payload.tone or "",
        }
    )
    return DescriptionImproveResponse(improved_description=improved.strip())
