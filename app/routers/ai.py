# AI-assisted project description improvements.
import os

from dotenv import load_dotenv
from fastapi import APIRouter, HTTPException, status
from langchain_core.prompts import ChatPromptTemplate
from langchain_openai import ChatOpenAI

from app.schemas import ImproveDescriptionRequest, ImproveDescriptionResponse

load_dotenv('.env_83dd65a4-d4cd-4ee0-9034-ee2cbf04d001', override=True)

router = APIRouter(prefix="/ai", tags=["ai"])


@router.post(
    "/improve-description",
    response_model=ImproveDescriptionResponse,
    status_code=status.HTTP_200_OK,
)
async def improve_description(
    payload: ImproveDescriptionRequest,
) -> ImproveDescriptionResponse:
    api_key = os.getenv("OPENAI_API_KEY")
    if not api_key:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="OPENAI_API_KEY is not set",
        )

    model_name = os.getenv("OPENAI_MODEL", "gpt-3.5-turbo")
    prompt = ChatPromptTemplate.from_messages(
        [
            (
                "system",
                "You improve project descriptions to be clear, concise, and professional. "
                "Return only the improved description text.",
            ),
            ("user", "Project description: {description}"),
        ]
    )

    llm = ChatOpenAI(
        model=model_name,
        openai_api_key=api_key,
        temperature=0.4,
    )
    chain = prompt | llm

    try:
        result = await chain.ainvoke({"description": payload.description})
    except Exception as exc:  # pragma: no cover - external dependency
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"OpenAI request failed: {exc}",
        ) from exc

    improved = result.content.strip()
    return ImproveDescriptionResponse(improved_description=improved)
