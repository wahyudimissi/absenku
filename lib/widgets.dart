import 'package:flutter/material.dart';
import 'theme.dart';
import 'models.dart';

// ===== Icons (SVG-like via IconData mapping) =====
class AppIcons {
  static const home = Icons.home_outlined;
  static const clock = Icons.access_time_outlined;
  static const list = Icons.list_alt_outlined;
  static const user = Icons.person_outline;
  static const users = Icons.people_outline;
  static const chart = Icons.bar_chart_outlined;
  static const bell = Icons.notifications_outlined;
  static const chev = Icons.chevron_right;
  static const loc = Icons.location_on_outlined;
  static const cam = Icons.camera_alt_outlined;
  static const logout = Icons.logout;
  static const qr = Icons.qr_code_outlined;
  static const nfc = Icons.nfc_outlined;
  static const finger = Icons.fingerprint;
  static const check = Icons.check_circle_outline;
  static const trash = Icons.delete_outline;
  static const send = Icons.send_outlined;
  static const edit = Icons.edit_outlined;
}

// ===== Card =====
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final Color? color;
  final Border? border;
  final VoidCallback? onTap;
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.border,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? context.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: border ?? Border.all(color: context.border),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ===== Badge =====
class AppBadge extends StatelessWidget {
  final String label;
  final String color; // success|warning|danger|muted
  const AppBadge(this.label, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: badgeBg(context, color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: badgeColor(context, color),
        ),
      ),
    );
  }
}

// ===== Buttons =====
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final String variant; // primary|accent|ghost|danger
  final Widget? icon;
  final double? maxWidth;
  const AppButton(
    this.label, {
    super.key,
    this.onPressed,
    this.variant = 'primary',
    this.icon,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    switch (variant) {
      case 'accent':
        bg = context.accent;
        fg = Colors.white;
        break;
      case 'ghost':
        bg = context.primarySoft;
        fg = context.primary;
        break;
      case 'danger':
        bg = context.dangerSoft;
        fg = context.danger;
        break;
      default:
        bg = context.primary;
        fg = Colors.white;
    }
    return SizedBox(
      width: maxWidth ?? double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          elevation: variant == 'accent' ? 8 : 0,
          shadowColor: variant == 'accent'
              ? context.accent.withValues(alpha: 0.4)
              : null,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
        child: icon != null
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [icon!, const SizedBox(width: 6), Text(label)],
              )
            : Text(label),
      ),
    );
  }
}

// ===== Field label =====
class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: context.primary,
      ),
    );
  }
}

// ===== Password field with visibility toggle =====
class PasswordField extends StatefulWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  const PasswordField({
    super.key,
    required this.label,
    this.hint = '••••••••',
    this.controller,
  });
  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(widget.label),
          const SizedBox(height: 6),
          TextField(
            controller: widget.controller,
            obscureText: _obscure,
            decoration: InputDecoration(
              hintText: widget.hint,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===== Profile row =====
class ProfileRow extends StatelessWidget {
  final String label;
  final String value;
  const ProfileRow(this.label, this.value, {super.key});
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: context.muted)),
          Flexible(
            child: Text(
              value,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

// ===== Stat pill =====
class StatPill extends StatelessWidget {
  final String num;
  final String label;
  final String color;
  const StatPill(this.num, this.label, this.color, {super.key});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        child: Column(
          children: [
            Text(
              num,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: badgeColor(context, color),
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 10, color: context.muted)),
          ],
        ),
      ),
    );
  }
}

// ===== Toggle =====
class AppToggle extends StatelessWidget {
  final bool value;
  final VoidCallback onChanged;
  const AppToggle({super.key, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onChanged,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 44,
        height: 24,
        decoration: BoxDecoration(
          color: value ? context.accent : context.border,
          borderRadius: BorderRadius.circular(20),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===== Confirm screen =====
class ConfirmScreen extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final List<ProfileRow> rows;
  final VoidCallback onDone;
  final String btnLabel;
  final Widget? extra;
  const ConfirmScreen({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    this.rows = const [],
    required this.onDone,
    this.btnLabel = 'Selesai',
    this.extra,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 34),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 17,
              color: context.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 12, color: context.muted)),
          const SizedBox(height: 20),
          ...rows,
          const SizedBox(height: 6),
          // ignore: use_null_aware_elements
          if (extra != null) extra!,
          Center(child: AppButton(btnLabel, maxWidth: 240, onPressed: onDone)),
        ],
      ),
    );
  }
}

// ===== Section title =====
class SectionTitle extends StatelessWidget {
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;
  const SectionTitle(this.text, {super.key, this.actionLabel, this.onAction});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
            color: context.primary,
          ),
        ),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionLabel!,
              style: TextStyle(
                color: context.accentDark,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

// ===== Avatar =====
class Avatar extends StatelessWidget {
  final String initials;
  final double size;
  final Color? bg;
  final Color? fg;
  final double radius;
  const Avatar(
    this.initials, {
    super.key,
    this.size = 36,
    this.bg,
    this.fg,
    this.radius = 10,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg ?? context.primarySoft,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: size * 0.33,
            color: fg ?? context.primary,
          ),
        ),
      ),
    );
  }
}
