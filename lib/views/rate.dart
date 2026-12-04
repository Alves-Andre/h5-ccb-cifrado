import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:h5_ccb_cifra/componets/custom_appbar.dart';
import 'package:h5_ccb_cifra/componets/custom_snackbar.dart';
import 'package:h5_ccb_cifra/componets/menu_drawer.dart';
import 'package:h5_ccb_cifra/theme/app_theme.dart';

class RateView extends StatefulWidget {
  const RateView({Key? key}) : super(key: key);

  @override
  State<RateView> createState() => _RateViewState();
}

class _RateViewState extends State<RateView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedStars = 5;

  static const String _storeUrl =
      'https://play.google.com/store/apps/details?id=com.example.projeto';

  String get _ratingLabel {
    switch (_selectedStars) {
      case 1:
        return 'Precisa melhorar bastante';
      case 2:
        return 'Pode melhorar';
      case 3:
        return 'Bom aplicativo';
      case 4:
        return 'Muito bom!';
      default:
        return 'Excelente! Muito obrigado!';
    }
  }

  Future<void> _submitReview() async {
    await Clipboard.setData(const ClipboardData(text: _storeUrl));
    if (!mounted) return;
    CustomSnackBar.showSnackBar(
      context,
      'Obrigado pela nota $_selectedStars/5! Link da loja copiado.',
      icon: Icons.star_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final starColor = AppColors.favoriteColor(brightness);

    return Scaffold(
      key: _scaffoldKey,
      appBar: CustomAppBar(
        title: 'Avaliar Aplicativo',
        subtitle: 'Sua opinião é essencial',
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      drawer: MenuDrawer(
        scaffoldKey: _scaffoldKey,
        currentRoute: 'rate',
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.star_rounded,
                          size: 36,
                          color: starColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Nos dê sua opinião',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Se você gostou do H5 CCB Cifra, avalie na loja de aplicativos. '
                      'Seu retorno ajuda a melhorar continuamente o aplicativo para todos os músicos.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final starValue = index + 1;
                        final active = starValue <= _selectedStars;
                        return IconButton(
                          tooltip: '$starValue estrela(s)',
                          iconSize: 38,
                          onPressed: () =>
                              setState(() => _selectedStars = starValue),
                          icon: Icon(
                            active
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: active
                                ? starColor
                                : AppColors.textSecondary(brightness),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _ratingLabel,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    ElevatedButton.icon(
                      onPressed: _submitReview,
                      icon: const Icon(Icons.rate_review_rounded, size: 18),
                      label: const Text('Enviar Avaliação'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
