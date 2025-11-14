# TaleTime Development Plan

## 🚨 CRITICAL: Development Workflow Rules
- **ALWAYS** use Mason bricks to generate feature/screen/widget skeletons FIRST
- **NEVER** write features from scratch - generate skeleton, then implement
- **APPLY** WIDGET_RULES.md and CUBIT_RULES.md to all implementations
- **TEST** each feature before marking complete

## Phase 1: Foundation & Setup ⚡ HIGH PRIORITY
- [ ] Initialize Firebase project and configure Firebase AI/Vertex AI
- [ ] Set up Firebase authentication and API keys in environment
- [ ] Configure NanoBanana model for image generation
- [ ] Create core module structure with error handling and base classes
- [ ] Set up dependency injection with GetIt
- [ ] Configure GoRouter for navigation
- [ ] Create age constants and filtering utilities

## Phase 2: User Management Feature 🎯 HIGH PRIORITY
- [ ] Generate user feature using Mason brick: `mason make feature --feature_name user --package_name user --use_local_datasource true`
- [ ] Implement SelectAgeScreen with age range selection (3-5, 6-8, 9-12)
- [ ] Create user profile entity and repository
- [ ] Implement age storage in SharedPreferences
- [ ] Add age verification logic for settings access
- [ ] Create SettingsScreen with age change functionality
- [ ] Apply WIDGET_RULES.md quality checks to screens
- [ ] Apply CUBIT_RULES.md quality checks to cubits
- [ ] Test age selection and persistence

## Phase 3: Character System 🦁 HIGH PRIORITY
- [ ] Generate character feature using Mason brick: `mason make feature --feature_name character --package_name character --use_local_datasource false`
- [ ] Implement SetupCharacterScreen with name input and trait selection
- [ ] Create character type selection (Animals, Mythical, People, Robots)
- [ ] Build trait selection chips with max 3 selections
- [ ] Integrate Firebase AI for character name generation
- [ ] Generate SelectCharacterScreen using Mason: `mason make screen --screen_name select_character --feature_name character`
- [ ] Implement character image generation with NanoBanana
- [ ] Create character persistence and reference storage
- [ ] Build character selection grid with 4 options
- [ ] Apply WIDGET_RULES.md and CUBIT_RULES.md quality checks
- [ ] Test character generation and consistency

## Phase 4: Story Creation Core 📚 HIGH PRIORITY
- [ ] Generate story feature using Mason brick: `mason make feature --feature_name story --package_name story --use_local_datasource true`
- [ ] Implement SetupStorySettingScreen with world selection
- [ ] Create setting categories (Natural, Historical, Futuristic, Fantasy, Urban)
- [ ] Generate SetupStoryLineScreen using Mason: `mason make screen --screen_name setup_storyline --feature_name story`
- [ ] Build mad-libs style template with clickable keywords
- [ ] Implement keyword selection bottom sheet
- [ ] Integrate Firebase AI for story content generation
- [ ] Create story context and template system
- [ ] Apply quality rules to all implementations
- [ ] Test story setup flow

## Phase 5: Interactive Story Flow 🎭 MEDIUM PRIORITY
- [ ] Generate StoryTaleScreen using Mason: `mason make screen --screen_name story_tale --feature_name story`
- [ ] Implement page-by-page story progression
- [ ] Create page flip animation between scenes
- [ ] Integrate AI image generation for story scenes
- [ ] Ensure character consistency in all generated images
- [ ] Generate StoryTaleEventScreen using Mason: `mason make screen --screen_name story_tale_event --feature_name story`
- [ ] Build decision point system with 2 choices
- [ ] Implement story branching based on choices
- [ ] Add loading states during AI generation
- [ ] Apply WIDGET_RULES.md and CUBIT_RULES.md
- [ ] Test complete story flow with events

## Phase 6: Story Management 💾 MEDIUM PRIORITY
- [ ] Generate StoryEndShareScreen using Mason: `mason make screen --screen_name story_end_share --feature_name story`
- [ ] Implement story completion celebration
- [ ] Build story saving to local storage
- [ ] Create share functionality with system share sheet
- [ ] Generate SavedStoryScreen using Mason: `mason make screen --screen_name saved_story --feature_name story`
- [ ] Build story library grid view
- [ ] Implement story deletion (single and bulk)
- [ ] Add story viewer for saved stories
- [ ] Apply quality rules to all screens
- [ ] Test save, load, and share functionality

## Phase 7: Navigation Hub 🏠 MEDIUM PRIORITY
- [ ] Generate menu feature using Mason brick: `mason make feature --feature_name menu --package_name menu --use_local_datasource false`
- [ ] Create MainMenuScreen with navigation options
- [ ] Implement animated menu buttons
- [ ] Add navigation to all major sections
- [ ] Build consistent back navigation
- [ ] Apply WIDGET_RULES.md to menu implementation
- [ ] Test navigation flows

## Phase 8: Polish & UX 🎨 LOW PRIORITY
- [ ] Implement age-appropriate visual themes
- [ ] Add loading animations and progress indicators
- [ ] Create error states with child-friendly messages
- [ ] Build help tooltips and visual instructions
- [ ] Add sound effects toggle (optional)
- [ ] Implement text size adjustment
- [ ] Create about/help section
- [ ] Apply final quality checks

## Phase 9: Testing & Optimization 🧪 LOW PRIORITY
- [ ] Write unit tests for all cubits
- [ ] Create widget tests for critical screens
- [ ] Build integration tests for complete flows
- [ ] Test with different age groups
- [ ] Optimize image loading and caching
- [ ] Implement retry logic for AI failures
- [ ] Add fallback content for errors
- [ ] Performance testing and optimization

## Phase 10: Final MVP Review ✅ FINAL
- [ ] Review all features against specifications
- [ ] Verify character consistency across all stories
- [ ] Test age-appropriate content filtering
- [ ] Validate save/share functionality
- [ ] Check navigation and back button behavior
- [ ] Ensure all quality rules are applied
- [ ] Final bug fixes and polish
- [ ] Prepare for release

## Completed ✓
- [x] Project initialization
- [x] Created comprehensive specifications in specs/
- [x] Set up CLAUDE.md with development guidelines
- [x] Updated PROMPT.md with TaleTime project context

## Notes & Reminders 📝
- **CRITICAL**: Always use NanoBanana model for image generation to ensure character consistency
- Use Mason bricks for ALL new feature/screen generation - never write from scratch
- Apply WIDGET_RULES.md after every widget implementation
- Apply CUBIT_RULES.md after every cubit implementation
- Test each phase before moving to the next
- Focus on MVP functionality - no extra features
- Character consistency is the #1 technical priority
- Age-appropriate content is the #1 safety priority
- Update this file after each completed task
- Commit and push changes regularly

## Success Metrics 🎯
- All 10 screens implemented and functional
- Character consistency maintained in 90%+ of images
- Story generation working for all age groups
- Save/share functionality operational
- No critical bugs or crashes
- Passes testing with target age groups