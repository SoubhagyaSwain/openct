class PostModel {
  final String posted_userid;
  final int post_id;
  final int cat_id;
  final String category;
   String like_status;
   int likes_count;
  final int comment_count;
  final String avatar;
  final String user_name;
  final String post;
  final String post_image;
  final String posted_at;

  PostModel(
      {
        required this.posted_userid,
        required this.post_id,
        required this.cat_id,
        required this.category,
        required this.like_status,
        required this.likes_count,
        required this.comment_count,
        required this.avatar,
        required this.user_name,
        required this.post,
        required this.post_image,
        required this.posted_at
      });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      posted_userid: json['posted_userid'],
      post_id: json['post_id'],
      cat_id: json['cat_id'],
      category: json['category'],
      like_status: json['like_status'],
      likes_count: json['likes_count'],
      comment_count: json['comment_count'],
      avatar: json['avatar'],
      user_name: json['user_name'],
      post: json['post'],
      post_image: json['post_image'],
      posted_at: json['posted_at'],
    );
  }
}