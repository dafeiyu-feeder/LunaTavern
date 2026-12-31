# Xingye (`com.xingye.app` v2.65.213) Full-Spectrum Technical Teardown & Flutter Adaptation Spec

- **Source APK**: `/Users/fatwhale/0-workspace/proj/LunaTavern/references/xingye-2.65.213/apks/xingye-2.65.213.apk` (166,552,738 bytes / 158.84 MiB, 9,921 entries, SHA-256 `c01668d7184a1e46251af932f53f0365a5c4e87a674e71e4024de33409ca5f84`)
- **Package / Version**: `com.xingye.app` / `2.65.213` (`versionCode=2650213`, `minSdk=26`, `targetSdk=36`, `compileSdk=36` / Android 16)
- **Product**: MiniMax Xingye (星野 / Talkie CN) — AI Companion, Roleplay, Multi-Agent Sandbox & Collectible Card App
- **Target Reference Consumer**: LunaTavern Mobile App (`/Users/fatwhale/0-workspace/proj/LunaTavern/apps/flutter_app` + `crates/luna-core`)
- **Sibling Benchmark**: ByteDance MaoXiang (`com.parallel.odyssey` v2.39.0) in [01-odyssey-apk-teardown-spec.md](file:///Users/fatwhale/0-workspace/proj/LunaTavern/references/parallel-odyssey-2.39.0/01-odyssey-apk-teardown-spec.md)

---

## 1. Architecture, Hybrid Runtime & Engineering Stack

### 1.1 Four-Engine UI & Hybrid Delivery Topology
Unlike MaoXiang (Native Android + ByteDance Lynx), Xingye runs a **four-layer UI stack** engineered for rapid product experimentation alongside native chat performance:

| Layer | Technology / Artifacts | Owned Product Surfaces |
| --- | --- | --- |
| **Core Native Views** | Android View / `ConstraintLayout` / `RecyclerView` / `ViewPager2` / `Markwon` (`io.noties.markwon`, 366 classes) | Main 1v1 Chat (`ChatActivity`), Group Chat (`ChatGroupActivity`), Story/Novel Chat, Card Draw, Voice Call |
| **Jetpack Compose** | `androidx.compose.*` (7,896 classes, Material 3 + Foundation + Animation) | New-gen native flows: Prompt editor (`ChatPromptComposeActivity`, gated by `use_chat_prompt_compose: true`), UGC v3 (`NativeUgcComposeActivity`), debug/settings panels |
| **React Native (Hermes + Fabric)** | `libreactnative.so` (6.28 MB) + `libhermes.so` (2.25 MB) + `librnscreens.so` + 5 hot-updatable `.bundle` packages (10.03 MB total) | `rn_main_xingye_android_v2` (base), `explore` (v65), `feed` (v8), `notice` (v32), `ugc` (v110); bridged via `com.weaver.app.react_weaver` (203 classes, `MXReactBridgeModule`, `MXUgcRNBridgeModule`) |
| **Offline H5 Container** | `assets/xingye_h5_next/` (1,845 files, 687 `.js`, 326 `.css`, 446 `.svg`, `bundle_version=786`, 112 mapped routes) | High-iteration campaigns, NPC Phone (`npc_phone`), Xclaw (`claw`, `claw-settings/heartbeat`), TxWorld intros/summaries, Playlet Studio, NPC Video Feed/Create, Dressup, Hybrid Memory, Weekly Reports, VIP Benefits |

### 1.2 Native `.so` Library Fingerprint (64 `arm64-v8a` libraries, 103.5 MB)
| Category | Key Libraries | Technical Purpose |
| --- | --- | --- |
| **Storage & IM Engine** | `librocksdb.so` (11.7 MB), `librocksdbjni.so` (10.5 MB), `libhyphenate.so` (7.1 MB), `libcipherdb.so` (1.58 MB), `libmmkv.so` (588 KB), `androidx.room` | High-throughput local message storage in RocksDB (`com.weaver.app.im.message_rocks`), Hyphenate (环信) encrypted IM transport, MMKV fast KV, Room structured tables |
| **Real-Time Voice / Audio / Lip-Sync** | `libagora-rtc-sdk.so` (10.9 MB), `libagora_lip_sync_extension.so` (6.9 MB), `libagora_spatial_audio_extension.so` (4.6 MB), `libagora_ai_noise_suppression_extension.so` (3.1 MB), `libagora_ai_echo_cancellation_extension.so` (2.5 MB), `libagora_audio_beauty_extension.so` (2.0 MB), `libvad_jni.so` (65 KB), `libMp3Codec.so` (6.3 MB), `libagora-soundtouch.so` | Full-duplex voice/video calls with real-time lip-sync, 3D spatial audio, AI noise/echo cancellation, voice beauty, on-device VAD (`maxInactiveSeconds=1.5`, `minEffectiveRecordingDuration=0.2s`), voice cloning & timbre preview |
| **Animation & Media Rendering** | `libpag.so` (3.37 MB, Tencent PAG Enterprise), `com.airbnb.lottie` (104 classes), `libglide-webp.so`, `libpl_droidsonroids_gif.so`, `libttmplayer_lite.so` (1.5 MB), `androidx.media3.exoplayer` (3,166 classes) | Multi-tier motion: PAG for heavy particle/shader effects (level-up, chat slot load, easter egg), 120fps Lottie for tab/loading micro-motion, ExoPlayer/Media3 + TTMPlayer for dynamic video backgrounds & live cards |
| **Stability, Telemetry & Security** | `libkoom-fast-dump.so` + `libkoom-strip-dump.so` (Kwai KOOM OOM monitor), `libverbanr.so` (`com.weaver.app.scaffold.anr`, 100 classes), `liblogan.so` (Meituan Logan logging), `libzstd.so` / `liblz4.so` / `libsnappy.so`, `libbspatch.so` (incremental updates), `libsecuritydevice.so` / `libzxprotect.so` / `libsmsdk.so` | Production-grade OOM/ANR capture with `RenderTraceSession` + `MemorySystemSampler` + `StartupElapsedClock`, binary diff hot-patching, anti-fraud device fingerprinting |

### 1.3 Core `com.weaver.app.*` & `com.xingye.*` Business Module Topology
Out of 107,718 total DEX classes (38 DEX files), **12,188 classes** belong to first-party namespaces (`com.weaver.*` + `com.xingye.*`), with clean `api` / `impl` / `router` modular boundaries:

| Module | Classes | Responsibility & Notable Subsystems |
| --- | ---: | --- |
| `com.weaver.app.business.chat` | 1,818 | 1v1 RP chat (`chat_v2`), Group Chat (`groupchat`), Story/Novel mode (`story`), Multi-agent Sandbox (`txworld`), Parallel Save Slots (`chatslot`), Memory Feed (`memory`), Deep Thinking Model Switch (`model_switch`), Real-time Voice Call (`voicecall`), Multi-select Export (`multi_select`: Memory / Notebook / Video / Article / Share) |
| `com.weaver.app.business.ugc` | 1,382 | Multi-generation creation pipeline (`ugcV2` + `ugc_v3` Compose + `v4`), Template Center, LoRA portrait learning (`UgcLoraLearningFragmentV2`), Voice Cloning & Synthesis, BGM picker, Dynamic Author Cards & Video Creation, Group Chat & Relationship Editor, Draft Box |
| `com.weaver.app.business.npc` | 1,013 | Character detail & social posts (`post`), Comments with attached Memories (`comment`), **Memories / Event Bonds / Style Templates** (`memories`), FM Audio Radio Player (`fm`), Plot & Branches (`plot`), Dynamic Video Moments (`moment`), Voyage Pass (`voyage`), Search & Shimmer Rankings (`search`) |
| `com.weaver.app.util.ui` / `widgets` / `markdown` / `bubble` | 776 | `TypeWriterMsgTextView`, `FoldTextView`, `MessageBubbleLayout`, `ChatBottomInputBgView`, `InnerBlurView` / `realtimeblur` / `blurview`, `DayNightView`, `Markwon` Markdown + Glide images + LaTeX (`jlatexmath`) + Tables, `BubbleManager` / `PatternInfo` |
| `com.weaver.app.business.card` | 577 | Collectible "Star Thought" (星念) gacha/draw (`CardDrawActivity`), Card Store & Secondary Market, Card Branches (`cardbranch`), Live Video Cards, Custom Card Themes, Card-to-Plot launching (`开启星念剧情`), Notebook source binding |
| `com.weaver.app.business.ad` | 463 | Ad mediation (AnyThink/TopOn, Pangle, GDT, Kwad, Baidu, AdMob) for rewarded video unlocks (extra rephrase / inspiration / rewind quota) |
| `com.weaver.app.business.setting` | 451 | Remote config/AB settings (`api.app`, `api.chat`, `api.ugc`, `api.memory`), Teenager/Guardian mode, Real-name auth |
| `com.weaver.app.business.feed` | 434 | Dual-column Waterfall Discovery (`feed_water_fall_*`), Full-screen Highlight Video Feed (`HighlightFeedActivity`), Inner Feed V2, Memory Feed, `FeedMemoryTrimCallback` |
| `com.weaver.app.im` | 406 | Dual IM stack: legacy `im.sdk` (Hyphenate) + `im.sdk_v2` (`ChatStreamMessageHandlerV2`, `ChatStreamCMDMessageHandlerV2`, `StreamMessageListener`), RocksDB message store (`im.message_rocks`) |
| `com.weaver.app.business.vip` / `level` / `spendlevel` / `payment` / `market` | 806 | Star Diamond (星钻) wallet, VIP / Pro VIP tiers (`VipDetailActivityV3`), Character Affinity/Star Level (`level`), Spend Level (`spendlevel`), Market Center |
| `com.weaver.app.business.slidebar` | 115 | In-chat right/left drawer: User Persona / Master Role (`UserRoleSettingActivity`), Global vs Per-NPC Persona, Prompt Composer (`ChatPromptComposeActivity`) |
| `com.weaver.app.business.agentsoul` | 52 | Proactive / Autonomous Agent ("Xclaw" powered by OpenClaw, heartbeat proactive messaging, QQ/WeChat bridge channels) |

---

## 2. Full Product & Gameplay Capabilities Discovered

1. **Multi-Mode Roleplay Engine**:
   - **Standard 1v1 Immersive Chat**: Full-bleed static or looping video portrait (`enable_chat_video_background: 1`, double-tap blank area to watch video background cleanly).
   - **Parallel Save Slots (`ChatSlot`)**: Create/switch independent timeline save slots per character (complete with `chat_slot_list_bg.pag` and `chat_slot_load.pag` transitions).
   - **Story / Novel Mode (`ChatStoryActivity` / `ChatNovelDetailActivity`)**: Long-form story reading with `FixedFadingBottomEdgeNestedScrollView`, click-to-continue Lottie (`chat_novel_click_to_continue.json`), achievement cards & celebration anims (`StoryAchievementAnimView`), and Challenge Progress Bar (0–100 score unlocking Phase 2 transformation).
   - **Multi-Character Group Chat (`ChatGroupActivity`)**: Custom member roster, speaker avatar switcher, relationship graph editor (`UgcAddRelationshipActivity`), multi-speaker narration/user/NPC prologues.
   - **TxWorld Multi-Agent Sandbox (`TxWorldGroupChatActivity` / `TxWorldCityPage`)**: Persistent world city with multiple autonomous residents (`tx_world_proactive_enabled: true`, `tx_world_moments_enabled: true`), dedicated deep starry palette (`#07101F` + `#FFD980`), resident directory, and world state summary.
   - **Xclaw Autonomous Agent (`agentsoul` + `/claw*` H5)**: Configurable heartbeat interval (proactive messaging), assistant vs roleplay bracket style toggle (`claw_style_assistant_desc` vs `claw_style_roleplay_desc`), cross-platform bindings (`qqbot`, `weixin`).
2. **Three-Tier Memory, Writing Style & Knowledge Ecosystem**:
   - **Tier 1 (Session Context & Rewind)**: Backtrack/rewind up to 30 days / 500 user messages (`backtrack_max_days_interval_v2: 30`, `backtrack_max_user_msg_count: 500`).
   - **Tier 2 (Event Bonds / 事件羁绊)**: `NpcMemoriesEventBondsActivity` lets users explicitly pin/remove key story events that the character must remember permanently.
   - **Tier 3 (Memory Books, Style Templates & Multi-Select Distillation)**: Users can multi-select chat messages (`ChatMultiSelectActivity`) to distill directly into **Memory (`GenerateMemoryBottomView`)**, **Notebook (`GenerateNotebookBottomView`)**, **Article (`ArticleBottomView`)**, or **Highlight Video (`GenerateVideoBottomView`)**; plus reusable **Style Templates** (`StyleTemplateCreateActivity`, max 200 memories `memory_create_max_count: 200`).
3. **In-Chat Lab Extensions ("TA 的手机" / Immersion Toys)**:
   - Ordered via `chat_function_order`: `reset`, `mobile` (TA 的手机: Tarot Divination, Dream Keeper updated daily each morning, Jotter 4 sticky notes per continuation, Echo/回响 favorite-quote collection), `secrect_space`, `exclusive_social_moment`, `dress_up` (换装), `call`, `pic`, `chat_slots`, `share`.
4. **Roleplay Writing Ergonomics**:
   - **Deep Thinking Model Switch**: Model selector with per-model capability tags + thinking-model inner monologue panel (`chat_thinking_view`) paired with sparkle Lottie (`chat_thinking_blingbling.json`) and ambient chime (`chat_thinking_world.mp3`).
   - **Bracket Frequency Control**: User-tunable bracket action/psychology frequency (High/Low) + Markdown bracket styling (`chat_brackets_style_type: "2"`, `enable_brackets_markdown: "1"`).
   - **`/旁白` Slash Command & Bilingual Mode**: Direct narration injection via `/旁白` and side-by-side bilingual voice/text learning mode.
   - **Separation of Public Intro vs Hidden Persona**: Explicit v2 migration separating public display `简介` (no prompt effect) from hidden `人设/设定` (drives LLM behavior).
5. **Voice, Timbre & FM Radio Ecosystem**:
   - Real-time Agora voice/video calls with Sleep Mode countdown timer (`chat_voice_call_sleep_mode_*`), voice cloning (`ugc_voice_clone_enable: true`), streaming voice handler (`StreamVoiceHandler`), and **FM Radio (`FMPlayerActivity`)** where any character's cloned timbre can narrate universal audio stories.
6. **Monetization & Quota Gates (Important Anti-Pattern Boundary for LunaTavern)**:
   - Heavy paywalls & ad-reward gates on core RP operations: per-message Star Diamonds for thinking models, daily quotas on Rephrase/Regenerate, Inspiration Suggestions, and Rewind/Backtrack (refillable via rewarded ads, diamonds, or VIP Pro), plus gacha Star Thought cards and affinity-gated chat limits.
   - **Strategic Takeaway for LunaTavern**: Adopt the **UX affordances** (multi-slot timelines, event-bond pinning, thinking monologue UI, bracket/narration controls, top-crop waterfall, elastic motion) while keeping all core RP operations **100% free, local-first, BYOK, and quota-free**.

---

## 3. Chat & Discovery UI Hierarchy and Exact Layout Specs

### 3.1 Immersive Chat Composition (`chat_page_with_bg_v2.xml` & `chat_story_page_layout.xml`)
```
ChatBlockTouchConstraintLayout (match_parent)
├── ChatPageBackgroundViewV2 (full-bleed AdaptWidthImageView / looping video + AiGenerateMarkView)
├── ConstraintLayout (@id/scrollContainer)
│   ├── View (@id/topBarrier, height=130dp..133dp — keeps messages below top chrome)
│   ├── ChatV2RecyclerView (@id/chatRecycler, paddingTop=10dp, marginTop=4dp, marginBottom=5dp)
│   ├── SingleChatBottomView (@id/bottomView -> chat_view_bottom_bar_layout)
│   └── ImageView (@id/toNewMsgBtn, 44x44dp, padding=14dp, marginEnd=12dp, marginBottom=20dp)
├── ChatPhaseUpgradeAnimView (full-screen PAG / phase-2 transition overlay)
├── View (@id/topMask, height=133dp, drawable=common_chat_shadow: #CC000000 -> #00000000 @ -90deg)
└── ChatTopNpcView (@id/topView)
```

### 3.2 Message Bubbles, Aside, Thinking & Input Bar Specs
- **AI Message Item (`chat_ai_message_item_v2.xml`)**:
  - Item vertical padding: `12dp` top / `12dp` bottom
  - Avatar: `32x32dp`, `marginStart=12dp`; Sender name: `11sp`, `text_c1` (`#E6FFFFFF`), `marginStart=6dp`
  - Bubble container (`MessageBubbleLayout`): `marginTop=19dp` (tucked cleanly under name), contains `TypeWriterMsgTextView` (`marginBottom=8dp`)
  - Floating Action Bar (`rephraseLayout`): background `common_chat_ai_rating_bg` (`mask_c2` `#66000000`, corner radius **`20dp`**), `marginTop=4dp`, **`marginEnd=77dp`**, housing `40x40dp` hit targets (`padding=8dp`) for Rephrase, Continue (`goOnIc` + `CommonLoadingButton`), Share, plus `quickActionDynamicArea` and `MessageVoiceBubbleLayout`
- **User Message Item (`chat_user_message_item_v2.xml`)**:
  - Right-aligned `32x32dp` avatar (`marginEnd=12dp`), `11sp` name (`paddingBottom=4dp`), `FoldTextView` (auto-collapses ultra-long user inputs), supports inline `68x68dp` emoji, `120x160dp` image attachment with `32dp` circular upload progress, and `52dp` link card.
- **Narration / Aside Item (`chat_aside_message_item_v2.xml`)**:
  - Centered pill (`chat_aside_message_bg_new`: `#33000000`, radius `8dp`) flanked on left/right by `0.5dp` hairlines (`white_35` `#59FFFFFF`, `marginHorizontal=12.5dp`), text `12sp` (`chat_aside_text_size`) or `14sp` (`chat_special_aside_text_size`) in `white_75` (`#BFFFFFFF`).
- **Thinking / Inner Monologue Block (`chat_thinking_view.xml`)**:
  - Title + `12x12dp` collapse chevron + thinking body in `text_c5` (`#59FFFFFF`, 35% white), separated from final dialogue by a `0.5dp` hairline (`opacity_c7` `#19FFFFFF`, `marginTop=10dp`).
- **Bottom Input Bar (`chat_view_bottom_bar_layout.xml`)**:
  - Above input: optional `syncAsideLyt` pill (`#66464646`, radius `19dp`, `marginHorizontal=30dp`, `marginBottom=16dp`), `ChatBottomActionsView` (quick action pills), `ChatRecommendView` (inspiration reply pager), collapsible `functionPanel` (`paddingBottom=34dp`) & `emojiPanel`.
  - Input row: `46dp` standard height across all controls! Left standalone `46x46dp` `memorySettingsEntry` (or `42x42dp` user persona avatar switcher `user_master_avatar`), central `ChatBottomInputBgView` with `ChatEditText`, voice input toggle (`43x46dp`, `15sp` `#E6FFFFFF`), `40x46dp` emoji/model/image/camera entries, `44x46dp` `functionEntry` (`+`), and swap-in `msgSendBtn` / `interruptsBtn` (`44x46dp`).
- **Waterfall Discovery Card (`feed_water_fall_npc_item.xml`)**:
  - Card background `#1D1D1F`, image uses **`TopCropImageView`** (anchors crop to top edge so portraits never chop heads/eyes) on `#0AFFFFFF` placeholder; metadata text `10sp`–`12sp`.

---

## 4. Color, Typography & Surface Token System (`design-tokens/`)

Xingye uses a **Dark-First Obsidian + Warm Champagne Gold** system (contrasting MaoXiang's cool slate + neon yellow):

| Semantic Role | Token | ARGB Hex | Usage |
| --- | --- | --- | --- |
| Primary Canvas | `bg_c1` | `#FF121214` | Root dark scaffold / feed canvas (with alpha steps `bg_c1_10`..`bg_c1_90`) |
| Elevated Surface / Sheet | `bg_c2` / `bg_c3` | `#FF1C1D20` / `#FF282A2E` | Bottom sheets, comment drawers, cards, input surfaces |
| Secondary Surface Tiers | `bg_c4` / `bg_c5` / `bg_c6` | `#FF33353B` / `#FF3E4047` / `#FF494C54` | Raised pills, drag handles (`#494C54`), active controls |
| Brand Gold Primary | `mc1` / `main_c1_1` | `#FFFFD980` | Primary CTA highlight, active tabs, TxWorld accent, creator rewards |
| Brand Gold Soft / Muted | `main_c1_2` / `mc5` / `mc6` | `#FFFFE4A6` / `#FFD6BC97` / `#FF69614E` | Secondary gold accents, borders, disabled gold fill |
| Secondary Cyber Cyan | `main_c2_1` / `main_c2_2` | `#FF2EA7FF` / `#FF2ED9FF` | System/feature badges, video guide borders |
| Alert / Coral Accent | `main_c3_1` / `mc3` | `#FFF55762` | Destructive actions, minor notice, likes |
| Text Hierarchy (On-Dark) | `text_c1`..`text_c5` | `#E6FFFFFF` (90%), `#BFFFFFFF` (75%), `#99FFFFFF` (60%), `#80FFFFFF` (50%), `#59FFFFFF` (35%) | 5-step calibrated alpha ramp (avoids harsh `#FFFFFFFF` glare on OLED) |
| Portrait Scrim Masks | `mask_c1` / `mask_c2` / `mask_c3` | `#B3000000` (70%) / `#66000000` (40%) / `#33000000` (20%) | Modal backdrop, floating action pills, aside capsules |
| Top Header Shadow | `common_chat_shadow` | `#CC000000` -> `#00000000` (`133dp`, `-90deg`) | Guarantees legible top controls over bright portraits |
| Glass Hairlines & Fills | `opacity_c5`..`opacity_c9` | `20%`, `15%`, `10%`, `6%`, `4%` white | Subtle card strokes and translucent button surfaces |
| Pro VIP Iridescent Ramp | `ProVip_card_color_1st..4th` | `#FFFFFBF2` -> `#FFFFEFCE` -> `#FFFFDCCD` -> `#FFE2A6EE` | Champagne-to-lavender metallic gradient |
| Typography & Fonts | `Barlow`, `Gilroy`, `Roboto` | `10sp` badge / `11sp` name / `12sp` aside / `14sp` special aside / `15sp` body & input / `20sp` novel title | Geometric numeric display (`Gilroy ExtraBold`, `Barlow SemiBold`) + clean CJK system sans |

---

## 5. Motion, Elastic Physics & Micro-Interaction Specification (`design-tokens/animations.json`)

### 5.1 Signature Two-Stage Elastic Motion Curves (Ready for Flutter)
Xingye's signature tactile feel comes from **asymmetric two-stage squash-and-stretch** on sheets and dialogs (a crisp `233ms` ≈ 14 frames @60Hz / 28 frames @120Hz entry overshoot followed by a gentle `500ms` elastic settle), paired with a snappy **`167ms`** exit:

| Motion Slot | APK Resource | Timing | Curves (Flutter `Cubic`) | Choreography |
| --- | --- | --- | --- | --- |
| **Bottom Sheet Enter (Full)** | `common_bottom_dialog_in` | Phase 1: `233ms` · Phase 2: `500ms` (offset `233ms`) | Translate: `Cubic(0.80, 0.00, 0.95, 1.00)` · Alpha: `Cubic(0.33, 0.00, 0.67, 1.00)` · Stretch: `Cubic(0.42, 0.03, 0.68, 0.98)` · Settle: **`Cubic(0.20, 0.00, 0.04, 1.61)`** | Slides only bottom `30% -> 0%`, fades `0 -> 1`, stretches `scaleY 0.98 -> 1.02` from bottom pivot (`0.5, 1.0`), then elastically settles `1.02 -> 1.00` (`*0.9803`) |
| **Bottom Sheet Enter (Compact)** | `common_bottom_dialog_in_small` | `233ms` + `500ms` | Stretch: `Cubic(0.42, 0.03, 0.68, 0.98)` · Settle: **`Cubic(0.10, 0.00, 0.09, 1.48)`** | Slides `90% -> 0%`, stronger spring stretch `scaleY 0.98 -> 1.05` then settles (`*0.952`) |
| **Center Dialog Enter (Normal / Small)** | `common_dialog_in` / `common_dialog_in_small` | `233ms` + `500ms` | Pop: `Cubic(1.00, 0.00, 0.00, 1.00)` · Settle: `Cubic(0.33, 0.00, 0.25, 1.00)` | Fades `0 -> 1` (`233ms`), scales `0.90` (or `0.80`) `-> 1.01`, then gently eases back to `1.00` (`*0.99`) |
| **Dialog Exit** | `common_dialog_out` | **`167ms`** | `Cubic(0.33, 0.00, 0.67, 1.00)` | Pure fast alpha `1 -> 0` (snappy dismissal, zero heavy reverse bounce) |
| **Side Drawer In / Out** | `animator_drawer_in` / `out` | `300ms` | Custom `@anim/interpolator` | Synchronizes `drawerTranslationX` (`1 <-> 0`) with scrim `backgroundAlpha` (`0 <-> 1`) |
| **Page Horizontal Slide** | `common_slide_enter/exit` | `300ms` | `DecelerateInterpolator` | Full-width horizontal push/pop |
| **Standard Fade** | `common_fade_in/out` | `300ms` | Linear / Ease | Overlay and mode transitions |

### 5.2 High-Frame-Rate Lottie & PAG Motion Architecture
- **120 FPS Lottie Micro-Animations**: `home_tab_main/discover/message/me.json`, `chat_ai_message_loading_new.json`, `chat_user_message_loading_new.json`, and `anim_chat_follow_complete.json` are authored at **`fr=120`** (`742ms–875ms`) specifically for 120Hz OLED displays.
- **Chat Animation Queue (`IChatAnimationQueueService` + `IChatAnimationTaskInterceptor`)**: Serializes competing in-chat celebrations (affinity level-up PAG, card drop, phase upgrade, achievement unlock, follow guide) so overlays never collide or drop frames during streaming.
- **Tencent PAG (`unpacked/pag/`, 9 files)**: Used for complex GPU-accelerated particle/gradient effects (`chat_slot_load.pag`, `chat_slot_list_bg.pag`, `chat_easter_egg.pag`, `chat_play_video_double_tap.pag`, `level_detail_*.pag`).
- **Stream Typewriter & UX Perceived-Speed Tricks**:
  - `TypeWriterMsgTextView` + `Typewriter` smooths streaming SSE/WS chunks (`enable_npc_text_stream_opt: true`).
  - Calibrated perceived-progress timers in `app_settings.json`: `chat_voice_fake_loading_time_ms: 6000`, `ugc_image_fake_loading_time_ms: 17000`, `ugc_card_fake_loading_time_ms: 27000` (prevents dead-stalled spinners on slow GenAI jobs).

---

## 6. Three-Way Architectural & Product Comparison (Xingye vs MaoXiang vs LunaTavern v1.5.0)

| Dimension | Xingye (`v2.65.213`) | MaoXiang (`v2.39.0`) | LunaTavern (`v1.5.0 build9`) |
| --- | --- | --- | --- |
| **Core Stack** | Native + Compose + 5 RN Bundles + 112 H5 Routes | Native Android + ByteDance Lynx/Gecko | **Flutter (Dart) + Rust Core (`luna-core` FFI)** |
| **Local Persistence** | RocksDB (messages) + SQLCipher + MMKV + Room | Native DB + Gecko cache | Local JSON/Repository + SharedPreferences + Rust core |
| **Visual Identity** | Deep Obsidian `#121214` + Warm Gold `#FFD980` (`text_c1..c5` 90%->35% alpha) | Cool Slate `#161823` + Neon Lemon `#FFEE00`, 4-layer portrait scrims | Warm Paper Day + Dark Night themes, `blur=0` default bubbles, configurable reading typography |
| **Chat Scrim & Bubble** | `133dp` `#CC000000->0` top shadow; `20dp` dark action pill under AI bubble; `12sp` flanked aside pill | `120dp` + `200dp` top fade + `72+96dp` bottom anchor; `56dp` right lane; `2dp` left bar for thinking | Smart opening excerpt + day/night bubble + custom dialogue/action colors; lacks top scroll-fade scrim |
| **Chat Modes** | 1v1 + Dynamic Video BG + **Parallel `ChatSlot`** + Story/Novel + Group Chat + **TxWorld** + Xclaw | **IM ↔ AVG dual-mode (`500ms` cross-fade)** + Drama branches + Theatrical Perform | 1v1 continuous story + fullscreen portrait peek; Discover supports Xingye waterfall + MaoXiang vertical feed |
| **Memory & Lore** | 3-tier: 30d/500-msg Rewind + **Event Bonds (manual pin)** + Memory Book / Style Templates / Multi-select distillation | Memory cards (with open/receive SFX) + Story panels | **SillyTavern WorldInfo (世界书)** + Regex scripts + HTML status bars + Presets (far stronger prompt control, weaker auto-distilled Event Bonds) |
| **Motion Language** | **Two-stage elastic (`233ms` stretch + `500ms` overshoot settle, `167ms` exit)** + 120fps Lottie + PAG + Animation Queue | **Asymmetric crisp (`200ms/150ms`, split alpha `210ms` + scale `420ms`)** + Scroll Idle Work Gate | Zero-duration chat route push (`Duration.zero`), mostly default Material curves, adaptive 120Hz frame-drop reducer (`_reduced`) |
| **Voice & Multimodal** | Agora RTC + Lip-Sync + Spatial Audio + Sleep Mode + Voice Clone + FM Radio | ByteDance SpeechEngine + Stream TTS + Typing SFX | Text-first RP + image picker/AI portrait gen; no TTS/voice call yet |
| **Business Model** | Heavy Star Diamond / VIP / Ad-reward gates on rephrase, rewind, thinking models | Freemium + membership | **Open / Local-First / BYOK — zero artificial RP quotas** |

---

## 7. Actionable Mapping to LunaTavern Codebase

1. **P0 — Visual Polish & Reading Ergonomics (`apps/flutter_app/lib/theme/`, `screens/discover_screen.dart`, `screens/chat_screen.dart`, `widgets/chat/message_bubble.dart`)**:
   - **Top-Crop Waterfall Portraits**: Ensure `DiscoverScreen`'s Xingye masonry cards use `Alignment.topCenter` (`BoxFit.cover`) like `TopCropImageView` so character faces are never clipped.
   - **Calibrated Top Scrim + Soft White Ramp**: Add a `133dp` `#CC000000 -> #00000000` top scrim (`ChatScreen`) and adopt Xingye's `text_c1..c5` (`90%/75%/60%/50%/35%` white) for dark mode instead of pure `#FFFFFFFF` glare.
   - **Compact Floating Action Pill + Thinking Hairline**: Adopt `20dp` translucent dark pill (`#66000000`) under the latest AI bubble for quick Regenerate / Continue / Edit, and separate reasoning text with a `0.5dp` `#19FFFFFF` divider (or MaoXiang's `2dp` left accent bar).
   - **Public Intro vs Hidden Persona Split**: In `CreateStudioScreen`, clarify/enforce display `简介` vs prompt-driving `人设` so creators can write spoiler-free blurbs without polluting system prompts.
2. **P0 — Motion System Upgrade (`apps/flutter_app/lib/theme/luna_theme.dart`, `screens/home_shell.dart`)**:
   - Replace `Duration.zero` route transitions and uniform curves with a dual-personality `LunaMotion` table: MaoXiang's crisp `200ms/150ms` for fast utility panels + Xingye's `233ms` stretch / `167ms` fade-out for flagship dialogs/sheets (auto-falling back to simple fade when `_reduced == true`).
3. **P1 — High-Value Roleplay Features (`crates/luna-core/`, `lib/state/app_state.dart`, `lib/models/`)**:
   - **Parallel Timeline Slots (`ChatSlot`)**: Extend multi-session support into named "存档位 / 平行线" (fork from any message node with branch title & timestamp — zero extra server cost, huge RP replayability!).
   - **Event Bonds (事件羁绊) & Multi-Select Distillation**: Let users long-press/multi-select chat turns to one-click summarize into a pinned `WorldInfo` entry or Character Memory Bond (directly bridging Xingye's best memory UX with LunaTavern's SillyTavern WorldInfo engine!).
   - **`/旁白` Quick Mode & Bracket Frequency Prompt Preset**: Add one-tap `/旁白` narration injection and a simple "括号描写频率（高/中/低）" toggle in chat settings.
   - **Stream Typewriter Smoother**: Add a frame-paced `StreamTypewriterBuffer` (combining Xingye `TypeWriterMsgTextView` + MaoXiang `StreamTextWriter`) so jittery BYOK APIs render like silky 120Hz native ink.
4. **P2 — Differentiating Ecosystem Expansions**:
   - **Local/BYOK TTS & "Read Aloud" Bubble** (lightweight OpenAI/Fish/Edge/MiniMax TTS API integration instead of heavy Agora RTC) + optional ambient thinking/typing SFX.
   - **Multi-Character Group Chat** (speaker selector + relationship notes, built directly on `crates/luna-core` prompt assembly).
   - **SQLite / Rust Embedded KV (`redb` / `sled` / SQLite) Migration** when chat histories scale to tens of thousands of turns (inspired by Xingye's RocksDB message storage without the 22 MB C++ binary overhead).
