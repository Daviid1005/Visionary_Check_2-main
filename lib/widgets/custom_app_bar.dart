import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/accessible_widget.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onSettingsPressed;
  final VoidCallback? onHistoryPressed;
  final VoidCallback? onDeletePressed;
  final VoidCallback? onBackPressed;
  final VoidCallback? onTipsPressed;
  final bool showBackButton;

  const CustomAppBar({
    Key? key,
    required this.title,
    this.onSettingsPressed,
    this.onHistoryPressed,
    this.onDeletePressed,
    this.onBackPressed,
    this.onTipsPressed,
    this.showBackButton = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface.withOpacity(0.95),
        border: Border(
          bottom: BorderSide(
            color: AppTheme.primary.withOpacity(0.15),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: kToolbarHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                // ── Leading ─────────────────────────────────────
                if (showBackButton)
                  _AppBarButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    description: 'Volver atrás',
                    onTap: onBackPressed ?? () => Navigator.pop(context),
                  )
                else
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: AppTheme.neonShadow(AppTheme.primary,
                          intensity: 0.6),
                    ),
                    child: const Icon(
                      Icons.currency_exchange_rounded,
                      color: AppTheme.textOnPrimary,
                      size: 20,
                    ),
                  ),

                const SizedBox(width: 12),

                // ── Título ───────────────────────────────────────
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (!showBackButton)
                        Text(
                          'Verificador de billetes',
                          style: TextStyle(
                            color: AppTheme.primary.withOpacity(0.8),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),

                // ── Actions ──────────────────────────────────────
                if (onDeletePressed != null)
                  _AppBarButton(
                    icon: Icons.delete_sweep_rounded,
                    description: 'Limpiar historial',
                    onTap: onDeletePressed!,
                    color: AppTheme.error,
                  ),
                if (onTipsPressed != null)
                  _AppBarButton(
                    icon: Icons.lightbulb_rounded,
                    description: 'Consejos de detección',
                    onTap: onTipsPressed!,
                    color: AppTheme.warning,
                  ),
                if (onHistoryPressed != null)
                  _AppBarButton(
                    icon: Icons.history_rounded,
                    description: 'Historial',
                    onTap: onHistoryPressed!,
                  ),
                if (onSettingsPressed != null)
                  _AppBarButton(
                    icon: Icons.tune_rounded,
                    description: 'Configuración',
                    onTap: onSettingsPressed!,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize =>
      const Size.fromHeight(kToolbarHeight + 1);
}

// ── Botón de la AppBar ────────────────────────────────────────────
class _AppBarButton extends StatelessWidget {
  final IconData icon;
  final String description;
  final VoidCallback onTap;
  final Color? color;

  const _AppBarButton({
    required this.icon,
    required this.description,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AccessibleWidget(
      description: description,
      onActivate: onTap,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Container(
          width: 38,
          height: 38,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: (color ?? AppTheme.primary).withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: (color ?? AppTheme.primary).withOpacity(0.25),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            color: color ?? AppTheme.primary,
            size: 18,
          ),
        ),
      ),
    );
  }
}