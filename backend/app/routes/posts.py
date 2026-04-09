from typing import List

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.routes.deps import get_current_user
from app.schemas.post import PostCreate, PostResponse, PostUpdate
from app.services.posts import (
    create_post,
    delete_post,
    get_all_posts,
    update_post,
)

router = APIRouter(tags=["posts"])


@router.get("/posts", response_model=List[PostResponse])
def list_posts(
    db: Session = Depends(get_db),
    current_user=Depends(get_current_user),
):
    return get_all_posts(db)


@router.post("/posts", response_model=PostResponse, status_code=status.HTTP_201_CREATED)
def create_new_post(
    post: PostCreate,
    db: Session = Depends(get_db),
    current_user=Depends(get_current_user),
):
    return create_post(db, post)


@router.put("/posts/{post_id}", response_model=PostResponse)
def update_existing_post(
    post_id: int,
    post: PostUpdate,
    db: Session = Depends(get_db),
    current_user=Depends(get_current_user),
):
    updated = update_post(db, post_id, post)
    if not updated:
        raise HTTPException(status_code=404, detail="Post not found")
    return updated


@router.delete("/posts/{post_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_existing_post(
    post_id: int,
    db: Session = Depends(get_db),
    current_user=Depends(get_current_user),
):
    deleted = delete_post(db, post_id)
    if not deleted:
        raise HTTPException(status_code=404, detail="Post not found")
