/// Static testimonials mirroring the website's home template fallback reviews
/// (paraphrased Yelp / Google / TripAdvisor highlights). The site renders these
/// when no `easy-testimonials` posts exist, so they match what users see today.
class Testimonial {
  const Testimonial({required this.name, required this.quote, required this.avatar});
  final String name;
  final String quote;
  final String avatar; // asset image url on the WP site

  String avatarUrl(String siteBase) => '$siteBase/cristiano-assets/$avatar';
}

const kTestimonials = <Testimonial>[
  Testimonial(
    name: 'Diner · via Yelp',
    quote:
        "A wide selection of dishes you don't normally find in the US, with flavors that make you feel you're actually in India.",
    avatar: 'testi-avatar-1.jpg',
  ),
  Testimonial(
    name: 'Guest · via Google',
    quote:
        "Amazing, flavorful food that isn't swimming in oil — consistently the best Indian restaurant in the area.",
    avatar: 'testi-avatar-2.jpg',
  ),
  Testimonial(
    name: 'Banquet & Cakes Client',
    quote:
        'They made a beautiful 3-tier cake for our engagement, exactly the design we wanted and delicious too. Thank you!',
    avatar: 'testi-avatar-3.jpg',
  ),
  Testimonial(
    name: 'Guest · via TripAdvisor',
    quote:
        'Authentic Chicken Tikka Masala and Biryani, with warm, attentive staff. Perfect for family dinners and celebrations.',
    avatar: 'testi-avatar-4.jpg',
  ),
];
