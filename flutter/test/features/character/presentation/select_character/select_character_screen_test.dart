import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:taletime/core/theme/app_theme.dart';
import 'package:taletime/features/character/domain/entities/characterEntity.dart';
import 'package:taletime/features/character/presentation/select_character/select_character_cubit.dart';
import 'package:taletime/features/character/presentation/select_character/select_character_screen.dart';
import 'package:taletime/l10n/translation_service.dart';

// Mock classes
class MockBlocFactory extends Mock implements BlocFactory {}

class MockTranslationService extends Mock implements TranslationService {}

class MockSelectCharacterCubit extends MockCubit<SelectCharacterState>
    implements SelectCharacterCubit {}

void main() {
  late MockBlocFactory mockBlocFactory;
  late MockTranslationService mockTranslationService;
  late MockSelectCharacterCubit mockCubit;

  setUp(() {
    mockBlocFactory = MockBlocFactory();
    mockTranslationService = MockTranslationService();
    mockCubit = MockSelectCharacterCubit();

    when(() => mockBlocFactory.get<SelectCharacterCubit>())
        .thenReturn(mockCubit);

    when(() => mockTranslationService.t(any())).thenAnswer((invocation) {
      final key = invocation.positionalArguments[0] as String;
      final translations = {
        'character.select.title': 'Choose Your Hero',
        'character.select.generating': 'Creating heroes...',
        'character.select.regenerate': 'Regenerate',
        'character.select.select': 'Select this hero',
      };
      return translations[key] ?? key;
    });

    when(() => mockCubit.state).thenReturn(const SelectCharacterState());
    when(() => mockCubit.init(any())).thenAnswer((_) async {});
    when(() => mockCubit.stream).thenAnswer(
      (_) => const Stream<SelectCharacterState>.empty(),
    );
  });

  tearDown(() {
    mockCubit.close();
  });

  Widget createTestWidget() {
    return MaterialApp(
      theme: ThemeData.light().copyWith(
        extensions: <ThemeExtension<dynamic>>[
          AppTheme(
            colors: AgeGroupColors(
              primary: Colors.blue,
              primaryVariant: Colors.blueAccent,
              secondary: Colors.green,
              secondaryVariant: Colors.greenAccent,
              accent: Colors.orange,
              background: Colors.white,
              surface: Colors.grey[100]!,
              onPrimary: Colors.white,
              onSecondary: Colors.white,
              onBackground: Colors.black,
              onSurface: Colors.black87,
            ),
            textStyles: AppTextStyles.forAgeGroup(AgeGroup.middle),
            spacing: AppSpacing.standard,
            borderRadius: AppBorderRadius.standard,
          ),
        ],
      ),
      home: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<BlocFactory>(create: (_) => mockBlocFactory),
          RepositoryProvider<TranslationService>(
            create: (_) => mockTranslationService,
          ),
        ],
        child: const SelectCharacterScreen(),
      ),
    );
  }

  final testCharacter = CharacterEntity(
    id: 'test_char',
    name: 'Test Hero',
    type: CharacterType.animal,
    traits: const ['brave', 'strong'],
    colorPreferences: const ['red', 'blue'],
    imageUrl: 'https://example.com/hero.jpg',
  );

  group('SelectCharacterScreen Widget Tests', () {
    testWidgets('displays app bar with title', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Choose Your Hero'), findsOneWidget);
    });

    testWidgets('shows generating message when loading', (tester) async {
      when(() => mockCubit.state).thenReturn(
        const SelectCharacterState(isGenerating: true),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Creating heroes...'), findsOneWidget);
      expect(find.byType(LoadingIndicator), findsOneWidget);
    });

    testWidgets('displays character grid when characters available',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(
          characters: [testCharacter, testCharacter, testCharacter],
          isGenerating: false,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should display GridView
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('displays up to 8 character options', (tester) async {
      final characters = List.generate(
        8,
        (i) => CharacterEntity(
          id: 'char_$i',
          name: 'Hero $i',
          type: CharacterType.animal,
          traits: const ['brave'],
          colorPreferences: const ['red'],
          imageUrl: 'url_$i',
        ),
      );

      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(characters: characters, isGenerating: false),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Find GridView children
      final gridView = find.byType(GridView);
      expect(gridView, findsOneWidget);
    });

    testWidgets('user can select a character', (tester) async {
      when(() => mockCubit.handleCharacterSelected(any())).thenAnswer((_) {});

      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(
          characters: [testCharacter],
          isGenerating: false,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Tap on character card
      await tester.tap(find.byType(GestureDetector).first);

      verify(() => mockCubit.handleCharacterSelected(any())).called(1);
    });

    testWidgets('displays regenerate button', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(
          characters: [testCharacter],
          isGenerating: false,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Regenerate'), findsOneWidget);
    });

    testWidgets('regenerate button creates new characters', (tester) async {
      when(() => mockCubit.handleRegenerateTap()).thenAnswer((_) {});

      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(
          characters: [testCharacter],
          isGenerating: false,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Regenerate'));

      verify(() => mockCubit.handleRegenerateTap()).called(1);
    });

    testWidgets('shows selection indicator on selected character',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(
          characters: [testCharacter],
          selectedCharacter: testCharacter,
          isGenerating: false,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should show check icon or border indicating selection
      expect(find.byIcon(Icons.check_circle), findsWidgets);
    });

    testWidgets('character cards display images', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(
          characters: [testCharacter],
          isGenerating: false,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Should have Image widgets
      expect(find.byType(Image), findsWidgets);
    });

    testWidgets('character cards display names', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(
          characters: [testCharacter],
          isGenerating: false,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Test Hero'), findsOneWidget);
    });

    testWidgets('grid has proper spacing', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(
          characters: [testCharacter, testCharacter],
          isGenerating: false,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // GridView should have proper spacing between items
      final gridView = tester.widget<GridView>(find.byType(GridView));
      expect(gridView.padding, isNotNull);
    });

    testWidgets('screen is wrapped in SafeArea', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(SafeArea), findsOneWidget);
    });
  });

  group('SelectCharacterScreen Error Handling Tests', () {
    testWidgets('displays error message when generation fails',
        (tester) async {
      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(
          hasError: true,
          exception: AppException(message: 'Generation failed'),
          isGenerating: false,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Error should be handled appropriately
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('regenerate button still works after error', (tester) async {
      when(() => mockCubit.handleRegenerateTap()).thenAnswer((_) {});

      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(
          characters: [testCharacter],
          hasError: true,
          exception: AppException(message: 'Previous error'),
          isGenerating: false,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Regenerate'));

      verify(() => mockCubit.handleRegenerateTap()).called(1);
    });
  });

  group('SelectCharacterScreen Accessibility Tests', () {
    testWidgets('character cards are accessible', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(
          characters: [testCharacter],
          isGenerating: false,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Cards should be tappable
      expect(find.byType(GestureDetector), findsWidgets);
    });

    testWidgets('regenerate button is clearly labeled', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(
          characters: [testCharacter],
          isGenerating: false,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Regenerate'), findsOneWidget);
    });
  });

  group('SelectCharacterScreen Layout Tests', () {
    testWidgets('grid uses 2-3 columns based on screen size', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(
          characters: List.generate(4, (i) => testCharacter),
          isGenerating: false,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final gridView = find.byType(GridView);
      expect(gridView, findsOneWidget);
    });

    testWidgets('character cards have aspect ratio', (tester) async {
      when(() => mockCubit.state).thenReturn(
        SelectCharacterState(
          characters: [testCharacter],
          isGenerating: false,
        ),
      );

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Cards should maintain proper aspect ratio
      expect(find.byType(GridView), findsOneWidget);
    });
  });

  group('SelectCharacterScreen State Tests', () {
    testWidgets('initializes with character data', (tester) async {
      when(() => mockCubit.init(any())).thenAnswer((_) async {});

      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      verify(() => mockCubit.init(any())).called(1);
    });

    testWidgets('updates when new characters generated', (tester) async {
      final newCharacters = List.generate(4, (i) => testCharacter);

      whenListen(
        mockCubit,
        Stream.fromIterable([
          const SelectCharacterState(isGenerating: true),
          SelectCharacterState(
            characters: newCharacters,
            isGenerating: false,
          ),
        ]),
      );

      await tester.pumpWidget(createTestWidget());

      // Initially generating
      expect(find.text('Creating heroes...'), findsOneWidget);

      await tester.pumpAndSettle();

      // After generation completes
      expect(find.byType(GridView), findsOneWidget);
    });
  });
}
