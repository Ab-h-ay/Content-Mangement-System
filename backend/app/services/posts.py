from typing import List, Optional

from sqlalchemy.orm import Session

from app.models.post import Post
from app.schemas.post import PostCreate, PostUpdate


def get_all_posts(db: Session) -> List[Post]:
    return db.query(Post).order_by(Post.created_at.desc()).all()


def get_post(db: Session, post_id: int) -> Optional[Post]:
    return db.query(Post).filter(Post.id == post_id).first()


def create_post(db: Session, post_data: PostCreate) -> Post:
    post = Post(title=post_data.title, content=post_data.content)
    db.add(post)
    db.commit()
    db.refresh(post)
    return post


def update_post(db: Session, post_id: int, post_data: PostUpdate) -> Optional[Post]:
    post = get_post(db, post_id)
    if not post:
        return None
    if post_data.title is not None:
        post.title = post_data.title
    if post_data.content is not None:
        post.content = post_data.content
    db.commit()
    db.refresh(post)
    return post


def delete_post(db: Session, post_id: int) -> bool:
    post = get_post(db, post_id)
    if not post:
        return False
    db.delete(post)
    db.commit()
    return True
