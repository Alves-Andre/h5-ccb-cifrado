import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:h5_ccb_cifra/componets/custom_appbar.dart';
import 'package:h5_ccb_cifra/componets/custom_snackbar.dart';
import 'package:h5_ccb_cifra/componets/menu_drawer.dart';
import 'package:h5_ccb_cifra/theme/app_theme.dart';

class DonateView extends StatefulWidget {
  const DonateView({Key? key}) : super(key: key);

  @override
  State<DonateView> createState() => _DonateViewState();
}

class _DonateViewState extends State<DonateView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const String _pixKey = '63.133.553/0001-32';

  Future<void> _copyPixKey() async {
    await Clipboard.setData(const ClipboardData(text: _pixKey));
    if (!mounted) return;
    CustomSnackBar.showSnackBar(
      context,
      'Chave PIX copiada para a área de transferência!',
      icon: Icons.check_circle_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      key: _scaffoldKey,
      appBar: CustomAppBar(
        title: 'Apoiar o Projeto',
        subtitle: 'Contribuição voluntária',
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      drawer: MenuDrawer(
        scaffoldKey: _scaffoldKey,
        currentRoute: 'donate',
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: colorScheme.secondaryContainer,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                              ),
                              child: Icon(
                                Icons.volunteer_activism_rounded,
                                color: colorScheme.onSecondaryContainer,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Apoie o H5 CCB Cifra',
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '100% gratuito para todos os músicos',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color:
                                          AppColors.textSecondary(brightness),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Se este aplicativo tem ajudado você nos ensaios e louvores e você deseja contribuir com o desenvolvimento e a manutenção contínua, qualquer valor é muito bem-vindo e totalmente opcional.',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Chave PIX',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            border: Border.all(
                              color: AppColors.borderColor(brightness),
                            ),
                          ),
                          child: Text(
                            _pixKey,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.primary,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        ElevatedButton.icon(
                          onPressed: _copyPixKey,
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          label: const Text('Copiar Chave PIX'),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Muito obrigado pelo seu apoio!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary(brightness),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
