from typing import Any

from pydantic import BaseModel, Field, field_validator


class GenerateRequest(BaseModel):
    scene: str = ""
    lighting: list[str] = Field(default_factory=list)
    style: list[str] = Field(default_factory=list)
    protagonistAction: list[str] = Field(default_factory=list)
    cameraAngle: list[str] = Field(default_factory=list)
    cameraMovement: list[str] = Field(default_factory=list)
    cameraDevice: list[str] = Field(default_factory=list)
    isNsfw: bool = True

    @field_validator(
        "lighting",
        "style",
        "protagonistAction",
        "cameraAngle",
        "cameraMovement",
        "cameraDevice",
        mode="before",
    )
    @classmethod
    def none_to_empty_list(cls, value: Any) -> Any:
        # Select2 may serialize empty multi-selects as null
        return [] if value is None else value
