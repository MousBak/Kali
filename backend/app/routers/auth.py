from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from sqlmodel import Session, select
from typing import Optional
from pydantic import BaseModel
from passlib.context import CryptContext
import uuid
import bcrypt

from ..database import get_session
from ..models import User

# Security Utils
# pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto") # Replace with direct bcrypt
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="auth/login", auto_error=False)

def verify_password(plain_password, hashed_password):
    if not hashed_password: return False
    return bcrypt.checkpw(plain_password.encode('utf-8'), hashed_password.encode('utf-8'))

def get_password_hash(password):
    return bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')

router = APIRouter(tags=["auth"])

# Schemas
class UserRegister(BaseModel):
    email: str
    password: str

class UserLogin(BaseModel):
    email: str
    password: str

# Dependency
async def get_current_user(token: Optional[str] = Depends(oauth2_scheme), session: Session = Depends(get_session)):
    # For MVP, token IS the user_id (UUID)
    # In V2, decode JWT here
    if token is None:
        print("DEBUG AUTH: Token is MISSING (None) from request headers")
        raise HTTPException(status_code=401, detail="Not authenticated")
        
    try:
        # print(f"DEBUG AUTH: Checking token: {token}") 
        user_uuid = uuid.UUID(token)
        user = session.get(User, user_uuid)
        if not user:
             print(f"DEBUG AUTH: User not found for token: {token}")
             raise HTTPException(status_code=401, detail="Invalid token user")
        return user
    except Exception as e:
        print(f"DEBUG AUTH: Error validating token '{token}': {e}")
        raise HTTPException(status_code=401, detail="Invalid token format")

@router.post("/auth/register")
def register(user_in: UserRegister, session: Session = Depends(get_session)):
    existing = session.exec(select(User).where(User.email == user_in.email)).first()
    if existing:
        raise HTTPException(status_code=400, detail="Email already registered")
    
    user = User(
        email=user_in.email,
        password_hash=get_password_hash(user_in.password),
        premium_status="free"
    )
    session.add(user)
    session.commit()
    session.refresh(user)
    return {"access_token": str(user.id), "token_type": "bearer", "user": user}

@router.post("/auth/login")
def login(form_data: OAuth2PasswordRequestForm = Depends(), session: Session = Depends(get_session)):
    user = session.exec(select(User).where(User.email == form_data.username)).first()
    if not user or not user.password_hash or not verify_password(form_data.password, user.password_hash):
        raise HTTPException(status_code=400, detail="Incorrect email or password")
    
    return {"access_token": str(user.id), "token_type": "bearer"}

@router.post("/auth/anonymous")
def anonymous_login(session: Session = Depends(get_session)):
    user = User(premium_status="free")
    session.add(user)
    session.commit()
    session.refresh(user)
    return {"access_token": str(user.id), "token_type": "bearer", "user": user}

@router.get("/me")
def get_me(user: User = Depends(get_current_user)):
    return user
