# AI-powered project description enhancement router.
import os

from dotenv import load_dotenv
from fastapi import APIRouter, Depends, HTTPException, status
from langchain_core.prompts import ChatPromptTemplate
from langchain_openai import ChatOpenAI
from pydantic import BaseModel

load_dotenv('.env_82208fe9-f12e-4e68-b91a-019ca6d345c9', override=True)

router = APIRouter(prefix="/ai", tags=["ai"])


class DescriptionEnhanceRequest(BaseModel):
    description: str
    context: str = ""


class DescriptionEnhanceResponse(BaseModel):
    original: str
    enhanced: str
    context: str = ""


ENHANCE_PROMPT = ChatPromptTemplate.from_messages(
    [
        (
            "system",
            (
                "You are an expert technical writer. Your job is to improve project or task descriptions "
                "to make them clearer, more professional, and more informative. "
                "Preserve the original intent but make the language precise, concise, and compelling. "
                "Return only the improved description text without any preamble or explanation."
            ),
        ),
        (
            "human",
            (
                "Please improve the following description{context_clause}:\n\n{description}"
            ),
        ),
    ]
)


def _get_llm() -> ChatOpenAI:
    api_key = os.getenv("OPENAI_API_KEY", "")
    if not api_key or api_key.startswith("sk-placeholder"):
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="OPENAI_API_KEY is not configured. Please set a valid key in the environment.",
        )
    return ChatOpenAI(
        model="gpt-3.5-turbo",
        temperature=0.7,
        openai_api_key=api_key,
    )


@router.post(
    "/enhance-description",
    response_model=DescriptionEnhanceResponse,
    summary="Enhance a project/task description using AI",
    description=(
        "Takes a raw project or task description and uses LangChain + OpenAI to produce "
        "a clearer, more professional, and more informative version."
    ),
)
async def enhance_description(
    payload: DescriptionEnhanceRequest,
) -> DescriptionEnhanceResponse:
    """Enhance a description using LangChain + OpenAI GPT."""
    if not payload.description.strip():
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="description must not be empty.",
        )

    llm = _get_llm()
    context_clause = f" (context: {payload.context})" if payload.context.strip() else ""
    chain = ENHANCE_PROMPT | llm

    try:
        result = await chain.ainvoke(
            {
                "description": payload.description,
                "context_clause": context_clause,
            }
        )
        enhanced_text = result.content.strip()
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"AI service error: {str(exc)}",
        ) from exc

    return DescriptionEnhanceResponse(
        original=payload.description,
        enhanced=enhanced_text,
        context=payload.context,
    )
