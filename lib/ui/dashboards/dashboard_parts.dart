import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/rbac/permissions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/money.dart';
import '../../data/models/app_user.dart';
import '../../data/models/enums.dart';
import '../../data/models/job.dart';
import '../../data/models/listing.dart';
import '../../data/models/property.dart';
import '../../data/models/role_subtype.dart';
import '../../data/models/vehicle.dart';
import '../../state/marketplace_controller.dart';
import '../../state/session_controller.dart';
import '../market/listing_detail_screen.dart';
import '../jobs/job_detail_screen.dart';
import '../widgets/brand.dart';
import '../widgets/common.dart';
import '../widgets/mockup_art.dart';
import '../widgets/place_map.dart';
import 'role_switcher.dart';
import '../../core/utils/crop_images.dart';

final _dateFmt = DateFormat('d MMM');

/// Light app bar that sits above the dashboard: brand lockup on the left,
/// the user's district and a notification bell on the right.
class HomeTopBar extends StatelessWidget {
  final AppUser user;
  const HomeTopBar({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const BlobMark(size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: user.role == UserRole.buyer
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.t('brand_name'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.primaryDark,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        session.t('brand_agri_market'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                : Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ActiveRoleButton(user: user),
                  ),
          ),
          const SizedBox(width: 8),
          // The header location doubles as the shortcut to "where am I on the
          // map", so the pin and the name are one tap target.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 96),
            child: PlaceLink(
              name: user.city?.trim().isNotEmpty == true
                  ? user.city!
                  : user.district,
              subtitle: user.city?.trim().isNotEmpty == true
                  ? user.district
                  : user.stateName,
              icon: Icons.location_on_outlined,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          _NotificationBell(user: user),
        ],
      ),
    );
  }
}

/// Bell with a red dot when the account still needs attention.
class _NotificationBell extends StatelessWidget {
  final AppUser user;
  const _NotificationBell({required this.user});

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketplaceController>();
    final session = context.watch<SessionController>();
    final pendingMoney =
        market.pendingIncomingPaise(user.id) > 0 ||
        market.pendingOutgoingPaise(user.id) > 0;
    final hasAlert = user.isPending || pendingMoney;

    return Semantics(
      label: session.t(hasAlert ? 'notifications_unread' : 'notifications'),
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => showSnack(
          context,
          session.t(hasAlert ? 'notifications_pending' : 'notifications_empty'),
        ),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.notifications_none,
                size: 23,
                color: AppColors.primary,
              ),
              if (hasAlert)
                PositionedDirectional(
                  end: 0,
                  top: 0,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.background, width: 1),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dark green header card: local-language greeting, verified role pill and
/// two circular INR stat rings.
class DashboardHeader extends StatelessWidget {
  final AppUser user;
  const DashboardHeader({super.key, required this.user});

  /// First name only — the greeting is personal, and full legal/company names
  /// overflow the card on narrow screens.
  String get _firstName {
    final parts = user.name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty || parts.first.isEmpty ? 'there' : parts.first;
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketplaceController>();
    final session = context.watch<SessionController>();
    // The rings follow the ACTIVE role. One account can drive, farm and run
    // a shop; showing the whole account's ledger under every role would put
    // the farm's crop income on the driver's screen.
    final (
      primaryLabel,
      primaryPaise,
      secondaryLabel,
      secondaryPaise,
    ) = switch (user.role) {
      UserRole.transport => (
        'Earned',
        market.tripEarningsPaise(user.id),
        'On trips',
        market.activeHaulsFor(user.id).fold(0, (s, b) => s + b.farePaise),
      ),
      UserRole.shopkeeper => (
        'Collected',
        market
            .shopOrders(user.id)
            .where((o) => o.paid)
            .fold(0, (s, o) => s + o.totalPaise),
        'Owed',
        market.shopDuesPaise(user.id),
      ),
      UserRole.buyer || UserRole.globalExporter || UserRole.foreignInvestor => (
        'Paid',
        market.clearedOutgoingPaise(user.id),
        'To Pay',
        market.pendingOutgoingPaise(user.id),
      ),
      // Landowners both earn and spend, so show what actually landed.
      _ => (
        'Cleared',
        market.clearedIncomingPaise(user.id),
        'Pending',
        market.pendingIncomingPaise(user.id),
      ),
    };

    return _UnifiedHeroCard(
      user: user,
      firstName: user.name.trim().isEmpty
          ? session.t('greeting_friend')
          : _firstName,
      primaryLabel: user.role == UserRole.buyer
          ? session.t('buyer_paid')
          : primaryLabel,
      primaryPaise: primaryPaise,
      secondaryLabel: user.role == UserRole.buyer
          ? session.t('buyer_to_pay')
          : secondaryLabel,
      secondaryPaise: secondaryPaise,
      showRoleSwitcher: user.role == UserRole.buyer,
      tagline: user.role == UserRole.buyer
          ? 'Grow · Trade · Prosper'
          : user.isPending
          ? 'PENDING APPROVAL'
          : 'VERIFIED',
    );
  }
}

/// Editorial dark-forest hero card shared across ALL marketplace roles so
/// Landowner, Driver, Shopkeeper, Broker, Labourer, Exporter, Investor, Taxi,
/// Rental, Property Owner, Admin, and Buyer all use the redesigned Home UI.
class _UnifiedHeroCard extends StatelessWidget {
  const _UnifiedHeroCard({
    required this.user,
    required this.firstName,
    required this.primaryLabel,
    required this.primaryPaise,
    required this.secondaryLabel,
    required this.secondaryPaise,
    required this.showRoleSwitcher,
    required this.tagline,
  });

  final AppUser user;
  final String firstName;
  final String primaryLabel;
  final int primaryPaise;
  final String secondaryLabel;
  final int secondaryPaise;
  final bool showRoleSwitcher;
  final String tagline;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final market = context.watch<MarketplaceController>();
    final listingCount = market.listingsFor(ListingChannel.toBuyers).length;
    final place = user.city?.trim().isNotEmpty == true
        ? user.city!
        : user.district;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 60% Primary obsidian-forest ledger card
              Expanded(
                flex: 6,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: [
                      const Positioned.fill(child: BuyerHeroSurface()),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          18,
                          18,
                          14,
                          18,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${session.t('greeting')}, $firstName',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textOnPrimary,
                                fontSize: 20,
                                height: 1.12,
                                letterSpacing: -0.4,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: AppColors.brandGreenOnDark,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        primaryLabel.toUpperCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: AppColors.textOnPrimary
                                              .withValues(alpha: 0.68),
                                          fontSize: 10,
                                          letterSpacing: 1.0,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Text(
                                    Money.format(primaryPaise),
                                    maxLines: 1,
                                    style: const TextStyle(
                                      color: AppColors.textOnPrimary,
                                      fontSize: 28,
                                      letterSpacing: -0.8,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // 40% Stacked secondary stat + role pill
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          14,
                          14,
                          12,
                          14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: AppColors.brandGold,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    secondaryLabel.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 9.5,
                                      letterSpacing: 0.9,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                Money.format(secondaryPaise),
                                maxLines: 1,
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 19,
                                  letterSpacing: -0.4,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: showRoleSwitcher
                            ? AppColors.brandGreen
                            : AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(14),
                        border: showRoleSwitcher
                            ? null
                            : Border.all(color: AppColors.border),
                      ),
                      alignment: Alignment.center,
                      child: showRoleSwitcher
                          ? ActiveRoleButton(user: user, compactOnDark: true)
                          : Text(
                              tagline,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 10,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Market Pulse ticker strip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.brandGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  place.isEmpty
                      ? '$listingCount active listing${listingCount == 1 ? '' : 's'}'
                      : '$listingCount active listing${listingCount == 1 ? '' : 's'} · $place',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'LIVE',
                style: TextStyle(
                  color: AppColors.brandGreen,
                  fontSize: 9.5,
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Horizontally scrolling strip of quick actions.
///
/// A wrapping grid pushed content below the fold once landowners gained eight
/// actions, so this scrolls sideways instead: about four tiles are visible and
/// the clipped next one signals there is more to swipe to.
///
/// The parent list applies a 16px inset, but the strip should bleed to both
/// screen edges. [OverflowBox] lets it render wider than its parent (negative
/// padding is not legal in Flutter), while the list's own inset keeps the first
/// tile aligned with the rest of the page.
class QuickActionsGrid extends StatelessWidget {
  final List<Widget> actions;

  /// Horizontal inset applied by the enclosing page.
  final double pageInset;

  /// Buyer has four actions and presents them in one compact row.
  final bool compactRow;

  const QuickActionsGrid({
    super.key,
    required this.actions,
    this.pageInset = 16,
    this.compactRow = false,
  });

  static const double _tileWidth = 86;
  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    if (compactRow) {
      return Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(child: actions[i]),
              ],
            ],
          ),
        ),
      );
    }
    final fullWidth = MediaQuery.sizeOf(context).width;

    return SizedBox(
      height: 96,
      child: OverflowBox(
        maxWidth: fullWidth,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: pageInset),
          itemCount: actions.length,
          separatorBuilder: (_, __) => const SizedBox(width: _gap),
          itemBuilder: (_, i) => SizedBox(width: _tileWidth, child: actions[i]),
        ),
      ),
    );
  }
}

class EmptyCard extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyCard({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: AppColors.textSecondary),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: onAction,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
              ),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

class ListingCard extends StatelessWidget {
  final Listing listing;
  final bool showBuy;
  final bool brokerMode;
  final bool investorMode;
  final bool photoStyle;

  const ListingCard({
    super.key,
    required this.listing,
    this.showBuy = false,
    this.brokerMode = false,
    this.investorMode = false,
    this.photoStyle = false,
  });

  void _open(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListingDetailScreen(
          listing: listing,
          brokerMode: brokerMode,
          investorMode: investorMode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    if (photoStyle) return _photoCard(context, session);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _open(context),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CropThumb(
                  imageAsset: listing.imageAsset,
                  cropName: listing.cropName,
                  width: 52,
                  height: 52,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.cropName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${listing.quantityQuintal.toStringAsFixed(0)} '
                      '${session.t('quantity_quintal')} · ${listing.district}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${Money.format(listing.pricePerQuintalPaise)} '
                          '${session.t('per_quintal')}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        if (listing.status != ListingStatus.active)
                          StatusPill.text(
                            session.t('listing_status_${listing.status.name}'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoCard(BuildContext context, SessionController session) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('buyer-listing-${listing.id}'),
          onTap: () => _open(context),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CropThumb(
                    imageAsset: listing.imageAsset,
                    cropName: listing.cropName,
                    width: 72,
                    height: 72,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        listing.cropName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 15,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              '${listing.quantityQuintal.toStringAsFixed(0)} '
                              '${session.t('quantity_quintal')} · ${listing.district}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${Money.format(listing.pricePerQuintalPaise)} '
                        '${session.t('per_quintal')}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: AppColors.primary,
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

/// Crop photograph with a graceful fallback if the asset is missing.
class CropThumb extends StatelessWidget {
  final String? imageAsset;
  final String cropName;
  final double? width;
  final double? height;

  const CropThumb({
    super.key,
    required this.cropName,
    this.imageAsset,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      CropImages.resolve(imageAsset: imageAsset, cropName: cropName),
      width: width,
      height: height,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        color: AppColors.primarySoft,
        child: Center(child: Icon(Icons.grass, color: AppColors.primary)),
      ),
    );
  }
}

/// Horizontally scrolling photo cards for the owner's own crop listings.
///
/// Photos make a crop far easier to recognise at a glance than a text row,
/// which matters for users who read slowly or are working in bright sunlight.
class MyListingsStrip extends StatelessWidget {
  final List<Listing> listings;
  final double pageInset;

  const MyListingsStrip({
    super.key,
    required this.listings,
    this.pageInset = 16,
  });

  @override
  Widget build(BuildContext context) {
    final fullWidth = MediaQuery.sizeOf(context).width;

    return SizedBox(
      height: 214,
      child: OverflowBox(
        maxWidth: fullWidth,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: pageInset),
          itemCount: listings.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) => _ListingPhotoCard(listing: listings[i]),
        ),
      ),
    );
  }
}

class _ListingPhotoCard extends StatelessWidget {
  final Listing listing;
  const _ListingPhotoCard({required this.listing});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 168,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ListingDetailScreen(listing: listing),
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(15),
                    ),
                    child: CropThumb(
                      imageAsset: listing.imageAsset,
                      cropName: listing.cropName,
                      width: double.infinity,
                      height: 104,
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: _ListingOverflowMenu(listing: listing),
                  ),
                  if (listing.status != ListingStatus.active)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: StatusPill.text(listing.status.label),
                    ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        listing.cropName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Quantity: ${listing.quantityQuintal.toStringAsFixed(0)} quintals',
                        textAlign: TextAlign.start,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${Money.format(listing.pricePerQuintalPaise)} / quintal',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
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
    );
  }
}

/// Overflow menu on a listing photo: mark sold / reserved / withdrawn.
class _ListingOverflowMenu extends StatelessWidget {
  final Listing listing;
  const _ListingOverflowMenu({required this.listing});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        shape: BoxShape.circle,
      ),
      child: PopupMenuButton<ListingStatus>(
        icon: const Icon(Icons.more_horiz, size: 18),
        iconSize: 18,
        padding: EdgeInsets.zero,
        tooltip: 'Listing options',
        constraints: const BoxConstraints(minWidth: 168),
        onSelected: (status) async {
          await context.read<MarketplaceController>().updateListingStatus(
            listing,
            status,
          );
          if (!context.mounted) return;
          showSnack(context, 'Listing marked ${status.label.toLowerCase()}.');
        },
        itemBuilder: (_) => ListingStatus.values
            .where((s) => s != listing.status)
            .map(
              (s) => PopupMenuItem<ListingStatus>(
                value: s,
                child: Text('Mark ${s.label.toLowerCase()}'),
              ),
            )
            .toList(),
      ),
    );
  }
}

class JobCard extends StatelessWidget {
  final Job job;
  final bool showApply;

  const JobCard({super.key, required this.job, this.showApply = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => JobDetailScreen(jobId: job.id),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    job.jobType == JobType.group ? Icons.groups : Icons.person,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      job.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  StatusPill.text(job.status.label),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _MetaChip(
                    icon: Icons.people_outline,
                    label: '${job.workersNeeded} needed',
                  ),
                  const SizedBox(width: 8),
                  _MetaChip(
                    icon: Icons.event_outlined,
                    label: _dateFmt.format(job.workDate),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    '${Money.format(job.wagePerWorkerPaise)} per worker',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  const Spacer(),
                  if (showApply)
                    const Text(
                      'Tap to apply',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class ApplicationCard extends StatelessWidget {
  final JobApplication application;
  const ApplicationCard({super.key, required this.application});

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketplaceController>();
    final job = market.jobs.where((j) => j.id == application.jobId).firstOrNull;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job?.title ?? 'Job',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    job == null
                        ? ''
                        : '${Money.format(job.wagePerWorkerPaise * application.groupSize)} · ${_dateFmt.format(job.workDate)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            StatusPill.text(application.status.label),
          ],
        ),
      ),
    );
  }
}

class WorkTypeBanner extends StatelessWidget {
  final LaborerType type;
  const WorkTypeBanner({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            type == LaborerType.groupWork ? Icons.groups : Icons.person,
            size: 30,
            color: AppColors.primary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type.label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  type.description,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CommissionSummary extends StatelessWidget {
  final int earnedPaise;
  final int pendingPaise;

  const CommissionSummary({
    super.key,
    required this.earnedPaise,
    required this.pendingPaise,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Metric(
              label: 'Commission Earned',
              value: Money.format(earnedPaise),
              color: AppColors.success,
            ),
          ),
          Container(width: 1, height: 40, color: AppColors.border),
          Expanded(
            child: _Metric(
              label: 'Awaiting Clearance',
              value: Money.format(pendingPaise),
              color: AppColors.pending,
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _Metric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  const VehicleCard({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final market = context.read<MarketplaceController>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                vehicle.subtype?.icon ??
                    switch (vehicle.category) {
                      VehicleCategory.goods => Icons.local_shipping,
                      VehicleCategory.passenger => Icons.local_taxi,
                      VehicleCategory.rental => Icons.vpn_key,
                    },
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle.vehicleType,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${vehicle.registrationNumber} · ${vehicle.capacityLabel}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${Money.format(vehicle.ratePaise)} / ${vehicle.rateUnit}',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: vehicle.available,
              activeThumbColor: AppColors.primary,
              onChanged: (_) => market.toggleVehicleAvailability(vehicle),
            ),
          ],
        ),
      ),
    );
  }
}

class BookingCard extends StatelessWidget {
  final VehicleBooking booking;
  final bool providerView;

  const BookingCard({
    super.key,
    required this.booking,
    this.providerView = false,
  });

  @override
  Widget build(BuildContext context) {
    final market = context.read<MarketplaceController>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Both ends of the trip are place names, so both link to the
                // map independently. A pickup point that is a landmark rather
                // than a town simply renders as plain text.
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: PlaceLink(
                          name: booking.pickup,
                          subtitle: 'Pickup',
                          showIcon: false,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Text(
                        ' → ',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Flexible(
                        child: PlaceLink(
                          name: booking.drop,
                          subtitle: 'Drop',
                          showIcon: false,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                StatusPill.text(booking.status.label),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${booking.vehicleLabel} · ${booking.quantityLabel}',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  Money.format(booking.farePaise),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
                const Spacer(),
                if (providerView && booking.status == BookingStatus.requested)
                  TextButton(
                    onPressed: () => market.updateBookingStatus(
                      booking,
                      BookingStatus.confirmed,
                    ),
                    child: const Text('Confirm'),
                  ),
                if (providerView && booking.status == BookingStatus.confirmed)
                  TextButton(
                    onPressed: () => market.updateBookingStatus(
                      booking,
                      BookingStatus.delivered,
                    ),
                    child: const Text('Mark delivered'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class InvestmentCard extends StatelessWidget {
  final Investment investment;
  const InvestmentCard({super.key, required this.investment});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    investment.projectTitle,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    investment.landownerName,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Money.format(investment.amountPaise),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                StatusPill.payment(investment.status),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ExporterBanner extends StatelessWidget {
  final AppUser user;
  const ExporterBanner({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.verified, color: AppColors.primary, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.companyName ?? user.name,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${user.country ?? ''} · Reg ${user.registrationNo ?? '—'}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AdminSummary extends StatelessWidget {
  final int totalUsers;
  final int pendingCount;
  final int listingCount;
  final int jobCount;

  const AdminSummary({
    super.key,
    required this.totalUsers,
    required this.pendingCount,
    required this.listingCount,
    required this.jobCount,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.1,
      children: [
        _AdminTile(label: 'Total Users', value: '$totalUsers'),
        _AdminTile(
          label: 'Pending Approval',
          value: '$pendingCount',
          highlight: pendingCount > 0,
        ),
        _AdminTile(label: 'Listings', value: '$listingCount'),
        _AdminTile(label: 'Jobs Posted', value: '$jobCount'),
      ],
    );
  }
}

class _AdminTile extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _AdminTile({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlight ? AppColors.pendingSoft : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlight ? AppColors.pending : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: highlight ? AppColors.pending : AppColors.primary,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class PendingUserCard extends StatelessWidget {
  final AppUser pendingUser;
  const PendingUserCard({super.key, required this.pendingUser});

  @override
  Widget build(BuildContext context) {
    final market = context.read<MarketplaceController>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pendingUser.companyName ?? pendingUser.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${pendingUser.roleLine} · ${pendingUser.phone}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const StatusPill(
                  label: 'Pending',
                  color: AppColors.pending,
                  background: AppColors.pendingSoft,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(42),
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                    ),
                    onPressed: () async {
                      await market.setVerification(
                        pendingUser,
                        VerificationStatus.rejected,
                      );
                      if (context.mounted) {
                        showSnack(context, 'Account rejected');
                      }
                    },
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(42),
                    ),
                    onPressed: () async {
                      await market.setVerification(
                        pendingUser,
                        VerificationStatus.approved,
                      );
                      if (context.mounted) {
                        showSnack(context, 'Account approved');
                      }
                    },
                    child: const Text('Approve'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Property & land rental
// ---------------------------------------------------------------------------

/// Human label for a property listing's lifecycle state.
String propertyStatusLabel(ListingStatus status) => switch (status) {
  ListingStatus.active => 'Available',
  ListingStatus.reserved => 'Reserved',
  ListingStatus.sold => 'Leased',
  ListingStatus.withdrawn => 'Withdrawn',
};

class PropertyCard extends StatelessWidget {
  final PropertyListing property;
  const PropertyCard({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionController>().user!;
    final isOwner = property.ownerId == user.id;
    final canEnquire =
        !isOwner &&
        property.status == ListingStatus.active &&
        user.can(Permission.browseProperty);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(property.kind.icon, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        property.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 3),
                      // Locality is free text typed by the owner, so it is not
                      // reliably mappable; the district behind it always is.
                      // Only that half links, with the locality carried into
                      // the map screen as context.
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${property.locality} · ',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          PlaceLink(
                            name: property.district,
                            subtitle:
                                '${property.locality} · ${property.title}',
                            iconSize: 12,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                StatusPill.text(propertyStatusLabel(property.status)),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _Tag(icon: Icons.straighten, text: property.areaLabel),
                _Tag(
                  icon: Icons.event_repeat,
                  text: 'Min ${property.leaseMonthsMin} mo',
                ),
                _Tag(
                  icon: Icons.event_available_outlined,
                  text: 'From ${_dateFmt.format(property.availableFrom)}',
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              property.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.35,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${Money.format(property.rentPerMonthPaise)} / month',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      'Deposit ${Money.format(property.depositPaise)}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                if (isOwner) _OwnerPropertyMenu(property: property),
                if (canEnquire)
                  FilledButton(
                    onPressed: () => _openEnquirySheet(context, property, user),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                    child: const Text('Enquire'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OwnerPropertyMenu extends StatelessWidget {
  final PropertyListing property;
  const _OwnerPropertyMenu({required this.property});

  @override
  Widget build(BuildContext context) {
    final market = context.read<MarketplaceController>();
    return PopupMenuButton<ListingStatus>(
      tooltip: 'Change status',
      icon: const Icon(Icons.more_horiz, color: AppColors.textSecondary),
      onSelected: (s) => market.updatePropertyStatus(property, s),
      itemBuilder: (_) => ListingStatus.values
          .where((s) => s != property.status)
          .map(
            (s) => PopupMenuItem<ListingStatus>(
              value: s,
              child: Text('Mark ${propertyStatusLabel(s).toLowerCase()}'),
            ),
          )
          .toList(),
    );
  }
}

Future<void> _openEnquirySheet(
  BuildContext context,
  PropertyListing property,
  AppUser seeker,
) async {
  final market = context.read<MarketplaceController>();
  final messageCtrl = TextEditingController();
  int months = property.leaseMonthsMin;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheet) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 18,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              property.title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            Text(
              '${Money.format(property.rentPerMonthPaise)}/month · '
              'deposit ${Money.format(property.depositPaise)}',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Lease duration',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton.filledTonal(
                  onPressed: months > property.leaseMonthsMin
                      ? () => setSheet(() => months -= 1)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      '$months months',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: months < 120
                      ? () => setSheet(() => months += 1)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: messageCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Message to owner',
                alignLabelWithHint: true,
                hintText: 'Intended use, start date, questions...',
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total lease value',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Text(
                    Money.format(property.rentPerMonthPaise * months),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                await market.raiseEnquiry(
                  property: property,
                  seeker: seeker,
                  months: months,
                  message: messageCtrl.text.trim(),
                );
                if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                if (context.mounted) {
                  showSnack(context, 'Enquiry sent to ${property.ownerName}');
                }
              },
              child: const Text('Send Enquiry'),
            ),
          ],
        ),
      ),
    ),
  );
  messageCtrl.dispose();
}

class EnquiryCard extends StatelessWidget {
  final PropertyEnquiry enquiry;
  final bool ownerView;

  const EnquiryCard({super.key, required this.enquiry, this.ownerView = false});

  @override
  Widget build(BuildContext context) {
    final market = context.read<MarketplaceController>();
    final open =
        enquiry.status == EnquiryStatus.open ||
        enquiry.status == EnquiryStatus.shortlisted;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    enquiry.propertyTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                StatusPill.text(enquiry.status.label),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              ownerView
                  ? '${enquiry.seekerName} · ${enquiry.months} months'
                  : '${enquiry.months} months · sent ${_dateFmt.format(enquiry.createdAt)}',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
            if (enquiry.message.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  enquiry.message,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
            if (ownerView && open) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  TextButton(
                    onPressed: () => market.setEnquiryStatus(
                      enquiry,
                      EnquiryStatus.declined,
                    ),
                    child: const Text('Decline'),
                  ),
                  const Spacer(),
                  if (enquiry.status == EnquiryStatus.open)
                    TextButton(
                      onPressed: () => market.setEnquiryStatus(
                        enquiry,
                        EnquiryStatus.shortlisted,
                      ),
                      child: const Text('Shortlist'),
                    ),
                  const SizedBox(width: 6),
                  FilledButton(
                    onPressed: () =>
                        market.setEnquiryStatus(enquiry, EnquiryStatus.agreed),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    child: const Text('Agree lease'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Tag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.textSecondary),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
