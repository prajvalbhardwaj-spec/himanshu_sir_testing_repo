# AI-powered description improvements.
import os

from dotenv import load_dotenv
from fastapi import APIRouter, HTTPException, status
from langchain_core.prompts import ChatPromptTemplate
from langchain_openai import ChatOpenAI

from app.schemas import DescriptionImproveRequest, DescriptionImproveResponse

load_dotenv('.env_5ebb87b6-64fd-44aa-a101-7a1b49d7b84d', override=True)

router = APIRouter(prefix="/ai", tags=["ai"])


@router.post("/improve", response_model=DescriptionImproveResponse, status_code=status.HTTP_200_OK)
async def improve_description(payload: DescriptionImproveRequest) -> DescriptionImproveResponse:
    api_key = os.getenv("OPENAI_API_KEY")
    if not api_key:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="OpenAI API key is not configured",
        )

    prompt = ChatPromptTemplate.from_template(
        "You are a helpful assistant that rewrites task descriptions to be clearer, "
        "more detailed, and actionable. Improve the following description without "
        "adding new requirements:\n\n{description}\n\nImproved description:"
    )
    llm = ChatOpenAI(openai_api_key=api_key, temperature=0.3, max_tokens=200)
    chain = prompt | llm
    response = chain.invoke({"description": payload.description})
    improved_text = response.content.strip()

    return DescriptionImproveResponse(improved_description=improved_text)
