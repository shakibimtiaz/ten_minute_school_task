# AI usage log

Tool: Claude Code (Claude Opus 5.5), in VS Code.

All prompts, in order.

## 1

> Fix the main file here. The first screen is NoticeView

## 2

> *(attached: Assessment Brief.pdf)*
>
> Now this is the assesment brief. I have initialized the colors in app_colors.dart and the images in image_path.dart. Now make this full app.
>
> Please remember for styling, make another file named style.dart under core folder and add the style here.
>
> Now implement the whole assesment.
>
> Please ask me if you need anything more from me

### Clarifying questions from the AI, and my answers

- **Stack:** the brief requires Riverpod (codegen), go_router, dio, freezed and easy_localization, but the project used GetX. Which stack?
  **Answer:** Follow the brief.
- **Mock data:** the brief asks for 12 notices but its sample has 5. Write 7 more?
  **Answer:** Yes, write 7 more.
