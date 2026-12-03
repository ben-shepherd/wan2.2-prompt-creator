"""3-stage WAN prompt pipeline — templates ported verbatim from CreatorService.java."""

from app.schemas import GenerateRequest
from app.services.ollama import ollama_client


def _join(values: list[str]) -> str:
    return ", ".join(values)


async def generate(payload: GenerateRequest) -> str:
    # isNsfw accepted for API parity; unused in prompt text (same as Java)
    refined_scene = await _generate_caption_and_character(payload.scene, payload.style)
    action_description = await _generate_action_description(
        refined_scene, payload.protagonistAction
    )
    return await _generate_final_prompts(
        action_description,
        payload.cameraAngle,
        payload.cameraMovement,
        payload.lighting,
        payload.cameraDevice,
    )


async def _generate_caption_and_character(scene: str, style: list[str]) -> str:
    style_string = _join(style)
    prompt = (
        "Based on the following scene description, create a more detailed and evocative "
        "version of the scene, including a detailed description of the main character.\n\n"
        f"Scene: {scene}\n"
        f"Style: {style_string}\n\n"
        "Generate a single, cohesive paragraph that vividly describes the scene and the "
        "character within it. The character description should include details about their "
        "appearance, clothing, and mood. The overall tone should be consistent with the "
        "specified style."
    )
    return await ollama_client.send_prompt(prompt)


async def _generate_action_description(
    refined_scene: str, protagonist_action: list[str]
) -> str:
    action_string = _join(protagonist_action)
    prompt = (
        "Given the following scene and character description, describe the action that "
        "is taking place.\n\n"
        f"Scene and Character: {refined_scene}\n"
        f"Action: {action_string}\n\n"
        "Generate a single, cohesive paragraph that describes the character performing "
        "the specified action within the scene. The description should be dynamic and "
        "engaging, and the tone should be consistent with the scene's style."
    )
    return await ollama_client.send_prompt(prompt)


async def _generate_final_prompts(
    action_description: str,
    camera_angle: list[str],
    camera_movement: list[str],
    lighting: list[str],
    camera_device: list[str],
) -> str:
    prompt = (
        "Based on the following action description, create a final, detailed prompt for "
        "an image-to-video AI model. The prompt should include details about the camera "
        "work and lighting.\n\n"
        f"Action Description: {action_description}\n"
        f"Camera Angle: {_join(camera_angle)}\n"
        f"Camera Movement: {_join(camera_movement)}\n"
        f"Lighting: {_join(lighting)}\n"
        f"Camera/Device: {_join(camera_device)}\n\n"
        "Generate a single, comprehensive prompt that includes all of these elements in "
        "a clear and concise manner. The prompt should be ready to be used with a video "
        "generation model. The final output must be only a single prompt, do not add any "
        "extra text or explanation. Your final answer must be a single block of text."
    )
    return await ollama_client.send_prompt(prompt)
