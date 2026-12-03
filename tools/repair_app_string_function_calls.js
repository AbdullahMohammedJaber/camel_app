const fs = require('fs');
const path = require('path');

const root = process.cwd();

const replacements = new Map([
  ['lib/features/conversation/conversation_item.dart', [
    ['AppStrings.sinceValueMinuteDiffInMinutes)', 'AppStrings.sinceValueMinute(diff.inMinutes)'],
  ]],
  ['lib/features/customer/auction/widget/chat_auction.dart', [
    ['AppStrings.sinceValueMinuteDiffInMinutes)', 'AppStrings.sinceValueMinute(diff.inMinutes)'],
    ['AppStrings.sinceValueHourDiffInHours)', 'AppStrings.sinceValueHour(diff.inHours)'],
    ['AppStrings.valueRiyal2WidgetBidAmount ?? 0)', 'AppStrings.valueRiyal2(widget.bid.amount ?? 0)'],
  ]],
  ['lib/features/customer/auction/widget/accept_reject_auction.dart', [
    ['AppStrings.valueRiyalAmount)', 'AppStrings.valueRiyal(amount)'],
  ]],
  ['lib/features/customer/auction/widget/anlayze_auction.dart', [
    ['AppStrings.valueRSStatrtPrice)', 'AppStrings.valueRS(statrtPrice)'],
    ['AppStrings.valueRS2CurrentPrice)', 'AppStrings.valueRS2(currentPrice)'],
  ]],
  ['lib/features/customer/auction/widget/history_auction.dart', [
    ['AppStrings.valueParticipantBidsLength)', 'AppStrings.valueParticipant(bids.length)'],
  ]],
  ['lib/features/customer/store/product/widget/product_item.dart', [
    ['AppStrings.valueDAsProductCustomerFixedPrice)', 'AppStrings.valueDAs(productCustomer.fixedPrice)'],
  ]],
  ['lib/features/seller/product/widget/product_item_seller.dart', [
    ['AppStrings.valueDAs2ProductSellerFixedPrice)', 'AppStrings.valueDAs2(productSeller.fixedPrice!)'],
  ]],
  ['lib/features/seller/product/widget/product_item_seller_state.dart', [
    ['AppStrings.valueDAs3ProductSellerFixedPrice)', 'AppStrings.valueDAs3(productSeller.fixedPrice)'],
  ]],
  ['lib/features/seller/product/widget/product_image_section.dart', [
    ['AppStrings.addMoreValueTotalCount)', 'AppStrings.addMoreValue(totalCount)'],
  ]],
  ['lib/features/seller/auction/widget/auction_images_section.dart', [
    ['AppStrings.addMoreValueTotalCount)', 'AppStrings.addMoreValue(totalCount)'],
  ]],
  ['lib/features/customer/profile/section_image.dart', [
    ['AppStrings.helloValueName)', 'AppStrings.helloValue(name)'],
    ['AppStrings.valueNqthPoints)', 'AppStrings.valueNqth(points)'],
  ]],
  ['lib/features/seller/profile/section_image.dart', [
    ['AppStrings.helloValue2HelperAuth().getUser()?.data?.fullname,', 'AppStrings.helloValue2(HelperAuth().getUser()?.data?.fullname),'],
  ]],
  ['lib/features/customer/search/filter_screen.dart', [
    ['AppStrings.chooseValueLabel)', 'AppStrings.chooseValue(label)'],
  ]],
  ['lib/features/seller/product/form_product_screen.dart', [
    ['AppStrings.yrjaEnterValueFieldName)', 'AppStrings.yrjaEnterValue(fieldName)'],
    ['AppStrings.valueMustToBeNumberAFieldName)', 'AppStrings.valueMustAnBeNumberA(fieldName)'],
    ['AppStrings.valueMustAnBeGreaterFromAwEqualNumberFieldName)', 'AppStrings.valueMustAnBeGreaterFromAwEqualNumber(fieldName)'],
  ]],
  ['lib/managment/customer/live/live_customer_cubit.dart', [
    ['AppStrings.happenedErrorInAgoraValueErr)', 'AppStrings.happenedErrorInAgoraValue(err)'],
  ]],
  ['lib/managment/notification/notification_cubit.dart', [
    ['AppStrings.ishaarValueSfhhValueIndex + 1, state.page)', 'AppStrings.ishaarValueSfhhValue(index + 1, state.page)'],
  ]],
  ['lib/features/seller/auction/widget/auction_seller_item.dart', [
    ['AppStrings.valueRS4WidgetAuctionSellerCurrentPrice ?? 0)', 'AppStrings.valueRS4(widget.auctionSeller.currentPrice ?? 0)'],
  ]],
  ['lib/features/customer/store/shop/details_shop.dart', [
    ['AppStrings.auctionsValueShopOpenAuctions ?? 0)', 'AppStrings.auctionsValue(shop.openAuctions ?? 0)'],
    ['AppStrings.productsValueShopProductsCount ?? 0)', 'AppStrings.productsValue(shop.productsCount ?? 0)'],
  ]],
]);

for (const [relative, pairs] of replacements) {
  const file = path.join(root, relative);
  let source = fs.readFileSync(file, 'utf8');
  for (const [from, to] of pairs) {
    source = source.split(from).join(to);
  }
  fs.writeFileSync(file, source, 'utf8');
}

let appStrings = fs.readFileSync(path.join(root, 'lib/util/constants/app_strings.dart'), 'utf8');
appStrings = appStrings.replace('AppStrings.arabicText);', 'AppStrings._();');
appStrings = appStrings.replace("static const String dateEnd = 'طھط§ط±ظٹط® ط§ظ„ظ†ظ‡ط§ظٹط©';", "static const String dateEnd = 'تاريخ النهاية';");
fs.writeFileSync(path.join(root, 'lib/util/constants/app_strings.dart'), appStrings, 'utf8');

console.log('Repaired AppStrings function calls.');
