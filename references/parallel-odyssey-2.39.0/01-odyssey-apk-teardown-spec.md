# Parallel Odyssey (`com.parallel.odyssey` v2.39.0) Full-Spectrum Technical Teardown & Flutter Adaptation Spec

- **Source APK**: `/Users/fatwhale/0-workspace/proj/LunaTavern/references/parallel-odyssey-2.39.0/apks/parallel-odyssey-2.39.0.apk` (209,035,460 bytes / 199.35 MiB, 21,184 entries, SHA-256 `f2b96b15df48d5e26a57de7f868c80dbf98bd58421c25a3ef87e34a2c1f82805`)
- **Package / Version**: `com.parallel.odyssey` / `2.39.0` (`versionCode=2390050`, `minSdk=26`, `targetSdk=34`, `compileSdk=34` / Android 14)
- **Product**: ByteDance MaoXiang (猫箱 / Parallel Odyssey) — AI Roleplay, Interactive Drama, Audio Theater & UGC Character App
- **Target Reference Consumer**: LunaTavern Mobile App (`/Users/fatwhale/0-workspace/proj/LunaTavern/apps/flutter_app` + `crates/luna-core`)
- **Sibling Benchmark**: MiniMax Xingye (`com.xingye.app` v2.65.213) in [01-xingye-apk-teardown-spec.md](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/xingye-2.65.213/01-xingye-apk-teardown-spec.md)

---

## 1. Architecture, Five-Engine Runtime & Engineering Stack

### 1.1 Five-Engine UI & Hybrid Delivery Topology
Even heavier than Xingye's 4-engine runtime, MaoXiang sits atop ByteDance's full Douyin/Pangle/Ecom shared platform and runs **five UI rendering stacks** plus an **embedded on-device Python/AI runtime**:

| Layer | Technology / Exact Class Defs | Owned Product Surfaces |
| --- | --- | --- |
| **Core Native Views** | Android View / `ConstraintLayout` / `RecyclerView` / Fresco (`SimpleDraweeView`) / `Markwon` (404 classes) / ByteDance `DUX` | Main IM & AVG Roleplay Chat (`MxChatActivity`, `StoryGameNewActivity`), `PerformChatActivity`, `BotMemoryActivity`, `StoryPanel`, Drama InnerFlow |
| **Jetpack Compose** | `androidx.compose.*` (**6,587** classes) | Newer native settings, creation flows, interactive widgets |
| **ByteDance Lynx** | `com.lynx.*` (**2,272** classes) + `liblynx.so` (4.30 MB) + `libyoga.so` + `liblynx_markdown.so` + `assets/lynx_core.js` | Dynamic cards (`PLCard`), Member/VIP center (`MemberLynxRouter`), Coin charge (`CoinLynxPanelFragment`), Collaborate Photo (`CollaborateLynxUrlStore`), bundled Ecom/Live SDK |
| **ByteDance RelaxUI** | `com.relax.*` (**1,489** classes) + `librelax.so` (1.27 MB) + `librelaxui.so` | ByteDance's lightweight next-gen native cross-platform UI engine |
| **TTWebView + Gecko + Forest** | `com.bytedance.forest` (318) + `com.bytedance.geckox` (125) + `assets/gecko_build_in/` | Offline web containers, Doubao character migration H5 (`doubao_h5_qianyi_*`), policy & web activities |
| **Dynamic Plugin ZIP** | `assets/944576906` (7.35 MB ZIP containing `classes.dex`) + `assets/gdt_plugin/gdtadv2.jar` (1.95 MB) | Runtime dynamic plugin loading & ad plugin isolation |

### 1.2 Native `.so` Library Fingerprint (153 `arm64-v8a` libraries, 108.79 MB)
| Category | Key Libraries | Technical Purpose |
| --- | --- | --- |
| **Audio, Speech & Effects** | `libaudioeffect.so` (**11.18 MB**, largest `.so`), `libspeechengine.so` (0.94 MB), `libbdmpg123.so`, `libaudio_fingerprint_sdk.so`, `libcoversong_sdk.so` | ByteDance SAMI speech/realtime audio, voice effects & timbre blending, ASR (`BatmobileASRTask`), TTS streaming (`StreamTtsCore`) |
| **On-Device Python & AI (Pitaya)** | `libAndroidPitayaCore.so` (5.59 MB), `libpy-cv-numpycv.so` (4.88 MB), `libpy-numpy.so` (3.33 MB), `libbytenn.so` (2.89 MB), `libpythonA.so` (2.13 MB), `libBDPythonVM.so` (0.40 MB), `libBDMicroPythonVM.so` (0.37 MB), `libNativeML.so` | Embedded Python + NumPy + OpenCV + ByteNN runtime (~20 MB total) for on-device ML inference, recommendation/ranking scripts, and CV/face tasks |
| **Networking & Transport** | `libsscronet.so` (6.65 MB), `libttcrypto.so` (1.18 MB), `libttboringssl.so`, `libvcn.so`, `libvctfo.so` | ByteDance TTNet / Cronet QUIC+HTTP3 transport, SSE LLM streaming, WebSocket Frontier long-link |
| **Multimedia, Video & Vector** | `libonetex.so` (6.31 MB), `libbmf_hydra.so` (4.30 MB), `libttffmpeg.so` (3.70 MB), `libsmash.so` (3.33 MB), `libttmplayer.so` (2.66 MB), `libliveplayer2.so` (1.68 MB), `libkrypton.so` (1.64 MB), `libskity.so` (1.49 MB), `libwasm.so` (1.02 MB), `libanimax.so` (0.66 MB), `libserval_svg.so` | Video drama playback, LivePhoto / dynamic portrait rendering, ByteDance Skity 2D vector engine & Animax vector/Lottie renderer |
| **Storage, Perf & Stability** | `libjato.so` (1.18 MB), `libkeva.so` (0.39 MB), `libsysoptimizer.so`, `libnpth*.so` (13 libs), `libtailor.so`, `libbytehook.so`, `libshadowhook.so`, `libgodzilla-sysopt.so`, `libmetasec_ml.so` (2.73 MB) | CPU/GC/ART boost (`Jato`), MMAP KV (`Keva`), native crash/ANR capture (`NPTH`), HPROF trimming (`Tailor`), PLT/inline hooks, anti-cheat risk control |

### 1.3 Exact First-Party DEX Module Topology (33 DEX, 310,515 Total Class Defs)
First-party namespaces account for **62,366 exact class definitions** across two primary roots: **`com.story.ai.*` (47,294 classes, 88 Manifest components)** and **`com.saina.*` (15,072 classes — Story API & Interactive Story Editor Protobuf/RPC models)**.

| Module | Exact Classes | Responsibility & Key Subsystems |
| --- | ---: | --- |
| `com.saina.story_api` / `story_editor` | 15,072 | `model` (12,696) + `rpc` (2,376): full strongly-typed schema & RPC layer for characters, stories, chapters, nodes, plot options, and editor state |
| `com.story.ai.biz.ugc` + `creation` + `ugc_agent` + `ugccommon` | 10,690 | Full character & interactive story creation studio, AI AutoCreator & UGCAgent, voice mixin (`SelectMixinVoiceActivity`), BGM picker, drawing styles, image/video model pickers, creator skins (`SkinPromptActivity`), album/collaborate photo |
| `com.story.ai.biz.game_common` | 4,815 | Shared chat primitives: IM/AVG bubbles, Deep Think area, Inspiration engine, `BotMemoryActivity`, response A/B choice, menus, portrait scrims |
| `com.story.ai.biz.botchat` + `game_bot` | 5,417 | Core RP chat host (`IM` + `AVG` dual-mode with `RenderPipeline`), ending cards (success/fail/off-topic), replay/backtrack, character settings & custom additive overlay (`customCharSettings`) |
| `com.story.ai.biz.story_panel` | 1,714 | Character detail drawer, conversation list bottom sheet, original story sheet |
| `com.story.ai.chatengine` + `botengine` + `chatcell` | 1,908 | Plugin-based chat state machine (`ChatEngineDslBuilder`, `EngineAllStateContainer`, `ChatEventQueue`, `HistoryMessageQueue`, `TypeWriterCursor`, `DeepThinkStrategyInterceptor`, `BackTrackPathEnum`) |
| `com.story.ai.biz.home` + `innerflow` + `recent` + `search` | 2,589 | Home tabs, full-screen swipeable discover inner flow, double-column cover masks, recent chats, search |
| `com.story.ai.biz.botpartner` | 1,142 | Multi-character partner & ensemble cast chat |
| `com.story.ai.biz.drama` | 804 | AI Comic Drama & Interactive Branching Video Drama (2x lock playback, community branch voting, custom write-your-own next episode, one-tap "我来聊聊" jump to chat) |
| `com.story.ai.datalayer` + `connection` | 900 | `StoryCacheLifecycleCoordinator`, `CacheBucket`, `LivePhotoResourceRepoV2`, `SseService`, `WebSocketService`, `HeartBeatService`, `IFrontierAnalyzer` |
| `com.story.ai.commercial` + `ad` + `llm_status` | 1,343 | Member VIP/SVIP (`MemberCenterActivity`), Cat Food coin wallet (`CoinChargeWrapperActivity`), GroMore rewarded video (`DrawRewardVideoActivity`, `RetentionDialog`), LLM energy/queue limit (`AdLimitDialogFragment`, `LLMQueueWindowController`) |
| `com.story.ai.biz.chatshare` + `chatperform` + `playmode` | 1,657 | Theatrical performance mode (`PerformChatActivity`), Dialogue/Opening video sharing, Chat-to-Handbook/Novel, Chat-to-Radio, Parallel World side-story theater |
| `com.story.ai.commonbiz.newinput` | 701 | V2 multi-modal input bar (text, bracket key, voice ASR, realtime voice switcher, image attachment, quick action bar) |
| `com.story.ai.service.audio` | 462 | SAMI realtime call (`RealtimeCallService`, `AudioForegroundService`), `BatmobileASRTask`, `StreamTtsCore`, `FeedTtsServiceImpl` preloader, `TypingTtsHelper` |

---

## 2. Storage, IM Protocol & Performance Engineering

- **Local Persistence**:
  - **`androidx.room` (238 classes)** for relational local records + **ByteDance `Keva` (57 classes)** MMAP key-value store (comparable to MMKV) + **`StoryCacheLifecycleCoordinator` / `CacheBucket`** managing eviction of feed/chat/LivePhoto caches.
  - Serialization: **Protobuf (115 classes)** + **Square Wire (73 classes)** + Gson, backing `com.saina.*` RPC contracts.
- **Transport & Streaming**:
  - Dual channel under `com.story.ai.connection`: **`SseService`** for LLM token streaming (including `DeepThinkSseEvent`) + **`WebSocketService`** (`HeartBeatService`, `WsInputInterceptService`, `NonStreamReceiveEvent`, `StreamReceiveEvent`) for push/realtime control, both routed over **TTNet / Cronet (`libsscronet.so`)**.
  - **Stream Smoothing**: `StreamTextWriter` + `TypeWriterCursor` + `TypewriterSnapshot` decouples network SSE bursts from UI text layout cadence; pairs with `TypingTtsHelper` for synchronized streaming speech.
- **Performance & Stability Governance**:
  - **Scroll Smoothness**: `FeedScrollIdleWorkGate` + `RVSlowScrollDetector` + `FeedScrollMetricTracker` + `ScrollPerformanceCollector` + `InnerAsyncLoadManager` (`FILOQueue` prioritizes most recently visible items!).
  - **Keyboard Sync**: `WindowInsetsAnimEndEpePlugin` synchronizes IME animation frames with input bottom margin (`22dp -> 10dp`).
  - **System-Level Guardrails**: ByteDance `Jato` (CPU boost/GC suppress during launch/scroll), `NPTH` (279 crash classes), `Tailor` (OOM HPROF compaction), `SysOptimizer` (169 classes), `ByteHook`/`ShadowHook`.

---

## 3. Full Product, Gameplay, Memory, Voice & Commercial Matrix

1. **Multi-Mode Roleplay & Derivative Content Matrix**:
   - **IM Continuous Chat vs AVG Visual-Novel Mode**: `500ms` pure-alpha cross-fade (`game_bot_story_im_fragment_alpha_in/out`), keeping the portrait background completely stationary; AVG mode anchors bubbles to the bottom to expose the character's face cleanly.
   - **Theatrical Performance Mode (`chatperform`)**: Adds chapter briefs, explicit chapter goals (`ChatTargetHolder`), completion/ending cards (success / fail / off-topic), and typewriter SFX (`chat_perform_player_typing_sound.mp3`).
   - **Interactive Comic Drama (`drama`)**: Full-screen episodic AI drama with slide-down 2x speed lock, community voting on next-episode branches, custom free-text branch writing (`"不喜欢下述选项，我要自己续写"`), and one-tap `"我来聊聊"` entry into character RP chat.
   - **Derivative Content Engines (`playmode` / `chatshare`)**:
     - **Chat-to-Handbook / Chat-to-Novel (`parallel_chattohandbook`)**: Converts real chat history into readable novel chapters with **one-tap jump back to original chat turns**.
     - **Chat-to-Radio (`parallel_chattoradio`)**: Background/screen-off audio drama playback supporting custom narrator voice and user's own voice.
     - **Side-Story Theater (`ParallelWorldWithoutYou`)**: Time-limited graphic theater showing "what the character does in a parallel world without you".
     - **Dialogue/Opening Video Sharing & AI Collaborate Photo** (`CollaboratePhotoGenImgActivity`).
2. **Dual-Track Memory + Additive Custom Persona Overlay**:
   - **Track 1 — "Ta 的记忆" (`BotMemoryActivity`)**: Split into **Profile Memory** + **Event Memory List** (`MemoryEventAdapter`), editable/manageable (behind VIP/ad gates) and screenshot-protected (`Screenshot_prohibition_memory`).
   - **Track 2 — "Ta 的心声" (`MemoryGenImgActivity`)**: Auto-generated inner-monologue + portrait cards triggered by conversation progress, paired with receive/open SFX (`inner_push_memory_*`), which can **one-tap replace the active chat background portrait** (`memory_card_action_replace`).
   - **Additive "专属设定" Overlay (`customCharSettings`)**: Lets a player append private personal lore/relationship twists **on top of a creator's character card without mutating the original card** (creator earns revenue share when opened).
   - **Story Chapter Success Conditions (`create_story_success_condition_*`)**: Creators define an explicit win condition to clear a chapter.
   - **Cross-App Migration**: Built-in **Doubao AI character migration** (`doubao_bot_message_qianyi_*`) importing avatars, personas, and chat history.
3. **Voice, Realtime Call & Multimodal Generation Stack**:
   - **ByteDance SAMI + Batmobile ASR**: Full-duplex voice call supporting **background conversation** via `AudioForegroundService`, with call congestion queue/schedule protection.
   - **Zero-Wait Feed TTS**: `FeedTtsServiceImpl` + `TtsPreloader` preloads character voice clips during feed browsing; `TTSMarkdownConfig` controls how Markdown/parenthetical narration is handled during TTS playback.
   - **Voice Mixin & Multi-Gen Models**: `SelectMixinVoiceActivity` blends timbres; built-in pickers for Image Models `1.0 / 2.0 / 2.1 / 3.0 / 4.0`, LivePhoto `0.5 / 1.0`, and **Seedance 2.5** video generation.
4. **Commercialization & Paywall Boundaries (Anti-Patterns for LunaTavern)**:
   - Currency: **Cat Food (`猫粮`)** + **VIP / SVIP + Per-Character VIP** + **GroMore Rewarded Video Ads** (with retention countdowns).
   - Gated RP surfaces: Chat energy pool (`"本喵能量已用完"` + `LLMQueueWindowController` slow-down dialog), daily cap on **Deep Thinking (`zh_longcot`)**, VIP/ad-unlock (N-minute window) on viewing/editing/doubling **Bot Memory**, per-turn Cat Food cost for **Heart Mode / Premium Chat Modes**, regeneration caps, and destructive backtrack (`confrim_undo_messages_text` permanently deletes subsequent turns and breaks handbook/radio purchases).
   - **Strategic Takeaway**: Both MaoXiang and Xingye monetize the exact same four RP pillars (Deep Thinking, Editable Memory, Unlimited Regenerate/Backtrack, High-Quality Modes) — validating them as the highest-retention features that LunaTavern can offer **100% free and local-first via BYOK**.

---

## 4. Chat UI Hierarchy & Exact Layout Specifications

### 4.1 Four-Layer Immersive Portrait Composition
Extracted from `fragment_main_bot_game_root.xml`, `game_fragment_roleplay_background.xml`, and `bot_widget_im_top_mask.xml`:

```
TouchHookFrameLayout (match_parent)
├── FragmentContainerView (@id/fragment_container_background)
│   └── BackgroundLayout (full-bleed character portrait / live photo / video)
│   ├── ImageView (@id/iv_full_mask: #33000000, toggled in IM mode)
│   ├── ImageView (@id/top_mask: height=120dp, gradient #57000000 -> #00000000, -90deg)
│   └── LinearLayout (@id/ll_bottom_mask: bottom-aligned)
│       ├── ImageView (@id/bottom_mask_top: height=72dp, soft fade)
│       └── ImageView (@id/bottom_mask_bottom: height=96dp..100dp, dark anchor)
├── StoryGestureLayout (single/double tap, long press, swipe-up/down/left/right)
│   ├── fcv_chat_container -> switches (500ms pure alpha) between:
│   │   ├── fragment_main_bot_im (ChatList + IMTopMaskView height=200dp #80000000->#00000000)
│   │   └── fragment_main_bot_avg (BottomScrollView + IntroductionLayout + bottom-anchored bubbles)
│   └── StoryInfoBar (bottom-aligned, marginH=16dp, marginV=24dp)
└── Input Bar V2 (game_common_layout_content_input_view_input_layout_v2)
```

> **120Hz Performance Insight**: Zero `BackdropFilter` / real-time Gaussian blur on individual chat bubbles. Contrast on bright portraits is guaranteed by stacked alpha gradients + pre-baked white icons with soft drop shadows (`*_with_shadow.webp`).

### 4.2 Chat Bubble, Deep Think, Input V2 & Memory Card Specs
- **Type Scale (`unpacked/design-tokens/typography.json`)**: `H0=24sp`, `H1=19sp`, `H2=18sp`, `H3=17sp`, `H4=16sp` | `B0=15sp`, `B1=14sp`, `B2=13sp`, `B3=12sp`, `B4=11sp`, `B5=10sp`.
- **NPC Bubble (`game_common_im_item_new_npc.xml`, `game_item_npc_chat.xml`)**:
  - Top spacing `16dp`, `marginStart=12dp`, **`marginEnd=56dp`** (reserves breathing lane & space for `32dp` `InspirationIcon`), padding `16dp H / 12dp V`.
  - Body text: **`16sp`**, `lineSpacingExtra=4dp`, ink **`#E60B1426`** (90% deep navy-black) or `#FF101519`.
  - Name tag notch: `13sp` white on `#99333333` (`topLeftRadius=12dp`) joined via a `20x20dp` concave SVG corner (`M20,0H0V20C0,3 3,0 20,0Z`, `#B3000000`).
  - Inline affordances: `"已被改写"` (`13sp` `#7A172631` + pencil), `"点击继续"` (`25dp` row), `bot_bottom_bar` (`36dp` height, `marginTop=8dp`), A/B preference card (`game_common_layout_npc_response_choice`, `124dp` height).
- **Deep Think / Reasoning Block (`game_common_layout_chat_chard_deep_think_area.xml`)**:
  - Header `16sp` `#B30B1426` + `16x16dp` loading icon; body features a **`2dp` left vertical accent bar** (`side_bar`), `marginStart=8dp`, **`15sp` `#7A172631`**, `lineSpacingExtra=4dp`.
- **Introduction Card (`IntroductionLayout`)**: `#E6000000` (90% black), radius `12dp`, `marginBottom=16dp`.
- **Input Bar V2 (`game_common_layout_content_input_view_input_layout_v2.xml`)**:
  - Main height `56dp`, `marginH=12dp`, dynamic bottom margin **`22dp` (keyboard hidden) ↔ `10dp` (keyboard visible)**, EditText `16sp`, `40x40dp` hit targets (`input_bracket`, `iv_switch_voice`, `iv_action_send`, `input_open_attachment`), `36dp` horizontal quick-action bar above input.
- **Bottom Sheets & Memory Cards**: Sheet top radius **`24dp`**, drag handle `36x4dp` (`#4DFFFFFF`, radius `2dp`); memory card `112dp` tall with `60x96dp` portrait thumbnail.

---

## 5. Color & Surface Token System (`unpacked/design-tokens/colors.json`)

| Role | Token | Light / Overlay | Dark / Night |
| --- | --- | --- | --- |
| Brand Accent | `Brand10` / `ShapeLemon` | `#FFFFEE00` / `#FFFFDD00` | `#FFFFDD00` |
| Brand Warm | `Brand20` / `Brand30` | `#FFFFD400` / `#FFE07800` | `#FFFFD400` |
| Primary Surface | `BGPrimary` / `BGCardSolid` | `#FFFFFFFF` | `#FF161823` / `#FF1D1F2A` |
| Immersive Black Overlays | `ImageOverlayBlackA15/25/50/75` | `#26000000`, `#40000000`, `#80000000`, `#BF000000` | same |
| Immersive Slate Glass | `ImageOverlayDarkGreyA30/60/85` | `#4D333333`, `#99333333`, `#D9333333` | same |
| On-Light Bubble Ink | `color_0B1426_90` / `TextBlackA48` | `#E60B1426` / `#7A172631` | — |
| On-Dark Text Ramp | `TextWhite` / `A75` / `A50` / `A20` | `#FFFFFFFF`, `#BFFFFFFF`, `#80FFFFFF`, `#33FFFFFF` | same |
| Interactive Option Pill | `drama_interactive_option_background` | Idle `#0FFFFFFF`, Pressed `#1FFFFFFF`, `radius=16dp` | same |

---

## 6. Motion & Micro-Interaction Specification (`unpacked/design-tokens/animations.json`)

| Motion Slot | APK Resource | Duration | Flutter Curve Equivalent | Behavior |
| --- | --- | --- | --- | --- |
| **Quick Panel Enter** | `game_common_panel_slide_in` | `200ms` | `Curves.decelerate` | Translate Y `60% -> 0%` + Alpha `0 -> 1` |
| **Quick Panel Exit** | `game_common_panel_slide_out` | `150ms` | `Curves.decelerate` | Translate Y `0% -> 60%` + Alpha `1 -> 0` |
| **Standard Sheet Enter/Exit** | `dux_panel_enter` / `exit` | `260ms` | `const Cubic(0.0, 0.4, 0.2, 1.0)` | Translate Y `100% <-> 0%` |
| **Notice / Memory Popup Enter** | `dux_notice_enter` | Alpha `210ms` / Scale `420ms` | Alpha `Cubic(0.0, 0.0, 0.4, 1.0)` / Scale `Cubic(0.0, 0.0, 0.0, 1.0)` | Split-track: fades in quickly, settles scale `0.8 -> 1.0` smoothly |
| **Notice / Memory Popup Exit** | `dux_notice_exit` | `120ms` | `const Cubic(0.3, 0.0, 0.9, 0.6)` | Alpha `1 -> 0` + Scale `1.0 -> 0.8` |
| **Toast Enter / Exit** | `dux_toast_enter` / `exit` | In: `90ms` alpha + `260ms` scale / Out: `150ms` | Overshoot-like / `Curves.easeOut` | Scale `0.9 <-> 1.0` + Alpha |
| **IM ↔ AVG Mode Switch** | `game_bot_story_im_fragment_alpha_in/out` | `500ms` | `Curves.linear` / `easeInOut` | Pure alpha cross-fade; portrait stays stationary |
| **Module Card Reveal** | `ui_components_ugc_enter_module_in` | `280ms` | `Curves.easeOutCubic` | Translate Y `6% -> 0%` + Alpha `0 -> 1` |
| **Press Feedback Button** | `ResizeAnimatedButton` | ~`100-150ms` | `Curves.easeOut` | Scale down on pointer down, spring back on release |

---

## 7. Three-Way Summary & Actionable Mapping to LunaTavern

| Dimension | MaoXiang (`v2.39.0`) | Xingye (`v2.65.213`) | LunaTavern (`v1.5.0`) |
| --- | --- | --- | --- |
| **Runtime** | 5 UI engines + 20 MB Pitaya Python/CV/AI (310K classes) | 4 UI engines (107K classes) | **Flutter + Rust FFI (single clean stack)** |
| **Storage & IM** | Room + Keva + Cronet + SSE/WS + Plugin `ChatEngine` | RocksDB + SQLCipher + MMKV + Hyphenate | Local JSON + Rust core |
| **Chat Scrim & Bubble** | 4-layer scrim (`120/200dp` top + `72+96dp` bottom), `56dp` right lane, `2dp` thinking bar, zero bubble blur | `133dp` `#CC000000->0` top scrim, `90%->35%` dark text ramp, `20dp` floating pill under AI bubble, top-crop waterfall | Zero-blur default bubbles, customizable typography; lacks top scroll-fade scrim & floating pill |
| **Flagship Gameplay** | **IM↔AVG `500ms` cross-fade**, Theatrical Perform, Interactive Drama, Chat-to-Novel/Radio | **Parallel `ChatSlot`**, Multi-select **Event Bonds**, Group Chat, TxWorld, Xclaw | 1v1 continuous + SillyTavern **WorldInfo + Regex + Presets** |
| **Customization** | **Additive `customCharSettings` overlay** (non-destructive per-user persona layer) | Public `简介` vs Hidden `人设` split, `/旁白`, bracket frequency toggle | Full V2 card & preset editor; lacks lightweight non-destructive overlay |
| **Motion** | **Asymmetric crisp (`200ms/150ms`, split alpha/scale)** + Scroll Idle Work Gate | **Two-stage elastic (`233ms` stretch + `500ms` settle, `167ms` exit)** + 120fps Lottie + PAG + Queue | `Duration.zero` route push, uniform `easeOutCubic`, adaptive `_reduced` frame-drop guard |

### Actionable Codebase Mapping for LunaTavern v1.6.0
1. **`apps/flutter_app/lib/theme/luna_theme.dart` & `screens/home_shell.dart` (P0)**:
   - Introduce `LunaMotion` combining MaoXiang's crisp utility curves (`200ms/150ms`, `260ms Cubic(0.0,0.4,0.2,1.0)`) and Xingye's elastic modal entry (`233ms` + `167ms` exit), replacing `Duration.zero` chat pushes.
   - Add `LunaOverlayTokens` (`topMask 120-133dp`, `imTopMask 200dp`, `bottomMaskTop 72dp`, `bottomMaskBottom 96dp`, `fullPortraitDim 20%`).
2. **`apps/flutter_app/lib/screens/chat_screen.dart` & `widgets/chat/message_bubble.dart` (P0/P1)**:
   - Add `200dp` top scroll-fade mask + `2dp` left accent bar for reasoning text + compact `"已被改写"` badge + dynamic `22dp <-> 10dp` keyboard bottom margin.
   - Add `ChatViewMode.im` ↔ `ChatViewMode.avg` toggle with `500ms` pure-alpha `AnimatedSwitcher`.
3. **`crates/luna-core/` & `apps/flutter_app/lib/models/` (P1)**:
   - Add non-destructive **`customOverlay` ("专属设定")** per character/session injected after base persona without mutating imported SillyTavern V2 cards.
   - Pair with Xingye-inspired **Parallel `ChatSlot` timelines** and **Event Bond distillation into WorldInfo** + `StreamTypewriterBuffer` with scroll-idle gating.
4. **Audio / TTS Extension (P2)**:
   - Adopt MaoXiang's `TypingTtsHelper` + `TTSMarkdownConfig` pattern (skip/filter parenthetical actions if configured) over lightweight BYOK TTS endpoints rather than heavy native RTC SDKs.
