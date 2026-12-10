import '../services/store_settings.dart';
import '../theme/app_theme.dart' show qar;
import 'mock_data.dart' show ContactInfo;

/// One numbered section of a legal page. Each block is a paragraph
/// (`String`) or a bulleted list (`List<String>`).
class LegalSection {
  final String heading;
  final List<Object> blocks;
  const LegalSection(this.heading, this.blocks);
}

class LegalDoc {
  final String title;
  final String intro;
  final List<LegalSection> sections;
  const LegalDoc(this.title, this.intro, this.sections);
}

/// Shown at the top of both pages; change it whenever either text changes.
const legalLastUpdated = '9 December 2026';

String get _company => ContactInfo.company;

String get _contactLine =>
    'Email ${ContactInfo.email}, telephone ${ContactInfo.phone} or mobile '
    '${ContactInfo.mobile}.';

/// Privacy Policy, written for Qatar's Law No. 13 of 2016 on Protecting
/// the Privacy of Personal Data (PDPPL) and describing what this store
/// actually collects.
LegalDoc privacyPolicy() => LegalDoc(
  'Privacy Policy',
  'This policy explains what personal data $_company ("AFLAH", "we", "us") '
      'collects when you use our online store, why we use it, who we share '
      'it with and the rights you have. We process personal data in '
      'accordance with Qatar\'s Law No. 13 of 2016 on Protecting the Privacy '
      'of Personal Data (the "PDPPL") and the guidelines issued under it.',
  [
    LegalSection('Who we are', [
      '$_company is the controller of the personal data described in this '
          'policy. You can reach us about anything in it: $_contactLine',
    ]),
    LegalSection('The personal data we collect', [
      'We only collect what we need to run the store:',
      [
        'Account details: your name, email address and mobile number, and '
            'for business accounts the business name. Your password is '
            'handled by our sign-in provider; we never see or store it.',
        'Delivery addresses you enter at checkout or save to your account, '
            'including the recipient\'s name and phone number.',
        'Orders: the products, quantities, prices, delivery charge, payment '
            'method and delivery status of each order, and the invoices we '
            'issue for them.',
        'Your cart and wishlist, so they follow you between devices when you '
            'are logged in.',
        'Reviews you write: your star rating, your review text and the name '
            'you choose to show with it.',
        'Back-in-stock requests: the email address you give us and the '
            'product you asked about.',
        'Messages you send us by email, telephone or WhatsApp.',
      ],
      'We do not collect card numbers online. When you pay by card on '
          'delivery, the payment is handled by the card terminal and its '
          'bank; we only record that the order was paid.',
      'We do not ask for special-category data under the PDPPL (such as '
          'health, religious or ethnic information). Please do not include '
          'it in reviews or messages.',
    ]),
    LegalSection('Why we use it, and our lawful basis', [
      [
        'To create and manage your account and let you log in.',
        'To take, prepare, deliver and invoice your orders, and to contact '
            'you about them.',
        'To keep your cart, wishlist and saved addresses.',
        'To publish your review once we have checked it, and to show the '
            'product\'s average rating.',
        'To email you once when a product you asked about is back in stock.',
        'To answer your questions and handle returns and complaints.',
        'To keep the store secure, prevent fraud and misuse, and meet our '
            'legal, accounting and tax obligations in Qatar.',
      ],
      'We process your data because you have given your consent (for '
          'example when you create an account, write a review or ask for a '
          'back-in-stock email), because it is necessary to fulfil the order '
          'you place with us, or because Qatari law requires it. Where we '
          'rely on consent you may withdraw it at any time; this does not '
          'affect processing that has already taken place.',
    ]),
    LegalSection('Marketing', [
      'We do not send you marketing messages unless you have agreed to '
          'receive them beforehand. Every marketing message will say it is '
          'from AFLAH and tell you how to stop further messages, and you can '
          'opt out at any time by contacting us. Order updates and '
          'back-in-stock emails you asked for are not marketing.',
    ]),
    LegalSection('Who we share it with', [
      'We do not sell your personal data. We share it only with:',
      [
        'Our technology providers, who host the store, its database and '
            'sign-in for us (Google Firebase, operated by Google). They '
            'process data only on our instructions.',
        'The people who deliver your order, who receive the recipient\'s '
            'name, phone number and address.',
        'Other visitors, who can see your name, rating and review text once '
            'your review is published.',
        'Government, regulatory or judicial authorities in Qatar when the '
            'law requires us to.',
      ],
    ]),
    LegalSection('Storage outside Qatar', [
      'Our hosting provider may store and process data on servers outside '
          'the State of Qatar. Where that happens we rely on the provider\'s '
          'contractual and technical safeguards so your data stays protected '
          'to the standard the PDPPL requires.',
    ]),
    LegalSection('How long we keep it', [
      [
        'Account details and saved addresses: while your account is open. '
            'If you ask us to close it, we delete them unless we must keep '
            'them for a reason below.',
        'Orders and invoices: for as long as Qatari commercial and tax law '
            'requires us to keep business records.',
        'Reviews: while they are published, or until you ask us to remove '
            'them.',
        'Back-in-stock requests: until we have emailed you, after which only '
            'a record that we did so is kept.',
        'Guest carts and wishlists: in your own browser only, until you '
            'clear its storage.',
      ],
    ]),
    LegalSection('Browser storage', [
      'We use your browser\'s storage to keep you logged in and to remember '
          'a guest cart and wishlist. We do not use advertising or tracking '
          'cookies. If you clear your browser\'s storage, you will be logged '
          'out and a guest cart will be emptied.',
    ]),
    LegalSection('How we protect it', [
      'Data is sent over encrypted connections (HTTPS). Access to our '
          'database is restricted so that customers can see only their own '
          'account, addresses and orders, and only authorised AFLAH staff '
          'can see orders and customer details. If a breach of your personal '
          'data is likely to cause you serious harm, we will notify you and '
          'the competent authority in Qatar as the PDPPL requires.',
    ]),
    LegalSection('Your rights', [
      'Under the PDPPL you may, free of charge:',
      [
        'Ask whether we process your personal data, and get a copy of it.',
        'Ask us to correct data that is inaccurate or incomplete. You can '
            'also change your name, phone number and addresses in My '
            'Account.',
        'Ask us to delete your data, or object to how we process it, where '
            'the processing is not necessary, is excessive or is unlawful.',
        'Withdraw any consent you have given.',
        'Be told when your data has been disclosed inaccurately.',
      ],
      'To use any of these rights, contact us using the details above. We '
          'may need to confirm your identity first, and we will reply within '
          'the time the PDPPL allows. If you are not satisfied with our '
          'answer, you may complain to the competent department responsible '
          'for personal data protection in Qatar.',
    ]),
    LegalSection('Children', [
      'Our store is meant for adults and is not directed at children. If you '
          'believe a child has given us personal data, please contact us and '
          'we will delete it.',
    ]),
    LegalSection('Changes to this policy', [
      'We may update this policy from time to time. The date at the top '
          'shows when it last changed. If a change materially affects how we '
          'use your data, we will tell you on the website or by email before '
          'it takes effect.',
    ]),
  ],
);

/// Terms and Conditions of sale and use, governed by Qatari law. Delivery
/// charges come from the live store settings so the text never goes stale.
LegalDoc termsAndConditions() {
  final delivery = StoreSettings.instance.delivery;
  final fee = qar(delivery.fee, decimals: false);
  final freeAbove = qar(delivery.freeAbove, decimals: false);
  return LegalDoc(
    'Terms & Conditions',
    'These terms apply when you use the AFLAH online store and when you '
        'buy from us. The store is operated by $_company in the State of '
        'Qatar. By creating an account or placing an order you agree to '
        'these terms and to our Privacy Policy. Nothing in them limits the '
        'rights you have under Qatar\'s Law No. 8 of 2008 on Consumer '
        'Protection or Law No. 16 of 2010 on Electronic Commerce and '
        'Transactions.',
    [
      LegalSection('Who we are', [
        '$_company${ContactInfo.crNumber.isEmpty ? '' : ', Commercial '
                      'Registration No. ${ContactInfo.crNumber}'}, State of Qatar. '
            '$_contactLine',
      ]),
      LegalSection('Using the store', [
        [
          'You must be at least 18 years old to create an account or place '
              'an order.',
          'Keep your login details private. You are responsible for orders '
              'placed from your account; tell us at once if you think '
              'someone else has used it.',
          'The details you give us (name, phone number, delivery address) '
              'must be accurate and your own, or those of someone who has '
              'agreed to receive the order.',
          'Business accounts are created by AFLAH for registered businesses '
              'and may have their own pricing or order numbering.',
          'Do not misuse the store: no attempts to break its security, '
              'scrape it, place fake orders or post unlawful content. We may '
              'suspend accounts that do.',
        ],
      ]),
      LegalSection('Products and prices', [
        'We describe our products and show their photos as accurately as we '
            'can. Photos are for illustration, and natural products can vary '
            'slightly from batch to batch in colour, texture and taste. '
            'Always read the label before use, especially if you have an '
            'allergy.',
        'Prices are in Qatari Riyals (QAR). The price you pay is the one '
            'shown when you place your order. If a product is listed at an '
            'obviously wrong price, we will contact you before delivery and '
            'you may cancel or accept the correct price.',
      ]),
      LegalSection('Orders', [
        'When you place an order you receive an order number, and you can '
            'follow its progress in My Orders. The contract for the products '
            'is made when we confirm your order. We may decline or cancel an '
            'order, for example if a product is out of stock or cannot be '
            'delivered to your address; if so we will tell you and refund '
            'anything you have paid.',
        'You may cancel an order free of charge until it has been sent for '
            'delivery by contacting us.',
      ]),
      LegalSection('Delivery', [
        [
          'We deliver to addresses within the State of Qatar.',
          'Delivery costs $fee per order, and is free for orders of '
              '$freeAbove or more. Delivery is always free for business '
              'accounts. The charge for your order is shown before you '
              'place it.',
          'Please make sure someone is available to receive the order at '
              'the address given. If we cannot deliver, we will contact you '
              'to arrange another time.',
          'Delivery times we give are estimates. We will tell you as soon as '
              'possible if your order is delayed.',
          'The products are your responsibility once they are handed over '
              'at the delivery address.',
        ],
      ]),
      LegalSection('Payment', [
        'You pay when your order is delivered, in QAR, by cash or by card '
            '(including NAPS) on the delivery terminal. An invoice for each '
            'delivered order is available in My Orders.',
      ]),
      LegalSection('Returns and refunds', [
        [
          'If a product arrives damaged, defective, past its expiry date or '
              'different from what you ordered, tell us within 7 days of '
              'delivery and we will replace it or refund you in full, '
              'including any delivery charge for it.',
          'You may also return unopened products in their original, sealed '
              'packaging within 7 days of delivery for a refund of the '
              'product price.',
          'For food safety, we cannot accept returns of opened or used food '
              'products unless they are faulty.',
          'Refunds are made by the same method you paid with, or as agreed '
              'with you, within a reasonable time after we receive the '
              'return.',
        ],
        'To start a return, contact us with your order number. These terms '
            'do not affect your rights under the Consumer Protection Law.',
      ]),
      LegalSection('Reviews', [
        'Reviews must be your honest opinion of a product you have used. '
            'They must not contain offensive, unlawful or misleading '
            'content, personal data of others, or advertising. We check '
            'every review before publishing it and may decline or remove '
            'any that break these rules. By submitting a review you allow '
            'us to show it, with the name you chose, on our store.',
      ]),
      LegalSection('Intellectual property', [
        'The AFLAH name and logo, and the text, photos and design of the '
            'store, belong to us or our licensors. You may not copy or use '
            'them for commercial purposes without our written permission.',
      ]),
      LegalSection('Our responsibility to you', [
        'We are responsible for losses you suffer that are a foreseeable '
            'result of our breaking these terms or failing to use reasonable '
            'care, up to the value of the order concerned, except where '
            'Qatari law does not allow liability to be limited. We are not '
            'responsible for delays or failures caused by events beyond our '
            'reasonable control.',
      ]),
      LegalSection('Changes to these terms', [
        'We may update these terms from time to time; the date at the top '
            'shows when they last changed. The terms in force when you place '
            'an order apply to that order.',
      ]),
      LegalSection('Governing law and disputes', [
        'These terms are governed by the laws of the State of Qatar. If you '
            'have a problem, please contact us first and we will try to '
            'resolve it quickly. Any dispute that cannot be resolved this way '
            'falls under the jurisdiction of the competent courts of the '
            'State of Qatar. You may also contact the Consumer Protection '
            'Department of the Ministry of Commerce and Industry.',
      ]),
    ],
  );
}
