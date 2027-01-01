# Automatio for Defold

Editor scripts for the [Defold](https://defold.com) editor. Ask a question from the menu, about your game or about the open file. An AI agent at [automatio.ai](https://automatio.ai), a large language model with a web search, looks it up, and the answer opens in the editor as a file with its sources.

![The answer to a question, open as a file in the editor with its links](docs/answer.png)

It helps with questions whose answer is on the web: which version brought a function, how others solved a problem, what a store asks for, whether a library still works with the current engine.

## Install

Open *game.project*, and add this line to *Project, Dependencies*:

```
https://github.com/automatio-co/defold-automatio/archive/refs/tags/v1.0.0.zip
```

Then choose *Project, Fetch Libraries*.

## Use

| Where | Command | What is sent |
| --- | --- | --- |
| Menu *Project* | **Ask Automatio...** | only your question |
| Right click in a code file, or on a file in *Assets* | **Ask Automatio About This File...** | your question, and the path and the text of this file, up to 12,000 characters |
| Menu *Project* | **Automatio API Key...** | the key, to check it |

The first question asks for an API key. Make one at [automatio.ai](https://automatio.ai) under Integrations, API keys, and switch on agent runs for it. It is free to start, with 1,000 credits and no card; paid plans start at $18 a month. The question in the picture cost 80 credits.

An answer takes from some seconds to a few minutes. You can go on working meanwhile; keep the project open until it is there. Answers are Markdown files in the folder `/automatio-answers`. They do not go into your game. Add the folder to `.gitignore` if you do not want to share them.

## Your key and your game

- The editor keeps the key encrypted in your own preferences, not in the project, so it is not shared with the project.
- The library is for the editor only. It adds nothing to a game unless you `require` its modules yourself. Do not do that: a key inside a game can be read by everyone who has the game.
- Questions go to `https://automatio.ai` and nowhere else, and only when you press *Ask*.
- The agent reads public web pages and changes nothing in your project. It is a language model and can be wrong, so check the sources.

## Tested

[CI](.github/workflows/ci.yml) opens this project in the real editor of Defold 1.14.2 on Linux and works it with mouse and keyboard: a wrong key, the right key, a question from the menu, a question from a code file. It also fetches the library into an empty project. The calls go to a stand-in there, which gives an answer the real agent wrote. Windows and macOS are not tested.

## Help

support@automatio.ai or an [issue](https://github.com/automatio-co/defold-automatio/issues). [MIT licence](LICENSE).
