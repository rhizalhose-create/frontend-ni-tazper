import 'package:flutter/material.dart';

class CustomTopNavbar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final List<Widget>? actions;
  final Widget? leading;
  final VoidCallback? onLeadingPressed;
  final Color? backgroundColor;
  final bool isDark;

  const CustomTopNavbar({
    super.key,
    required this.title,
    required this.subtitle,
    this.actions,
    this.leading,
    this.onLeadingPressed,
    this.backgroundColor,
    this.isDark = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;

    // Dynamic sizing based on screen width
    final horizontalPadding = isMobile ? 14.0 : (isTablet ? 20.0 : 24.0);
    final verticalPadding = isMobile ? 8.0 : 12.0;
    final titleFontSize = isMobile ? 16.0 : 18.0;
    final subtitleFontSize = isMobile ? 11.0 : 13.0;
    final iconSize = isMobile ? 18.0 : 20.0;
    final spacing = isMobile ? 10.0 : 14.0;

    final bgColor =
        backgroundColor ?? (isDark ? Colors.transparent : Colors.white);
    final textColor = isDark ? Colors.white : Colors.black87;
    final secondaryTextColor = isDark ? Colors.white70 : Colors.black54;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        gradient: isDark
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.blue.shade600, Colors.blue.shade800],
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.25 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          child: Row(
            children: [
              // Leading button/icon
              if (leading != null)
                leading!
              else if (onLeadingPressed != null)
                GestureDetector(
                  onTap: onLeadingPressed,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.15)
                          : Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.1)
                            : Colors.blue.shade200,
                        width: 1,
                      ),
                    ),
                    padding: EdgeInsets.all(isMobile ? 6 : 8),
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      color: isDark ? Colors.white : Colors.blue.shade600,
                      size: iconSize,
                    ),
                  ),
                ),
              SizedBox(width: spacing),

              // Title and subtitle
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: titleFontSize,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                        letterSpacing: 0.3,
                        height: 1.2,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      SizedBox(height: isMobile ? 2 : 3),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: subtitleFontSize,
                          fontWeight: FontWeight.w500,
                          color: secondaryTextColor,
                          letterSpacing: 0.2,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Action buttons
              if (actions != null && actions!.isNotEmpty) ...[
                SizedBox(width: spacing),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: actions!
                        .map(
                          (action) => Padding(
                            padding: EdgeInsets.only(left: isMobile ? 6 : 8),
                            child: action,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
