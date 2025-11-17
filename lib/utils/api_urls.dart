class ApiUrls{
  static var baseURL ='https://openct.co';
  static var appendURL = '$baseURL/admin/api2';
  static var sendOTPURL = '$appendURL/sms/send.php';
  static var verifyOTPURL = '$appendURL/sms/validate.php';
  static var loginURL = '$appendURL/user_login.php';
  static var registerURL = '$appendURL/register_user.php';
  static var topImageURL = '$appendURL/top_image.php';
  static var bannerURL = '$appendURL/top_banner.php';
  static var categoryURL = '$appendURL/category.php';
  static var bottomAdURL = '$appendURL/ads_banner.php';

  //TALK WITH EXPERT
  static var expertBannerURL = '$appendURL/expert_banners.php';
  static var expertsListURL = '$appendURL/talk_with_experts.php';
  static var expertDetailsURL = '$appendURL/detailed_talk_with_experts.php';

  //EVENTS
  static var eventBannerURL = '$appendURL/event_banners.php';
  static var eventsListURL = '$appendURL/events.php';
  static var eventDetailsURL = '$appendURL/event_details.php';
  static var eventTicketDetailsURL = '$appendURL/event_ticket_details.php';
  static var bookEventURL = '$appendURL/book_event.php';
  static var bookedEventsListURL = '$appendURL/event_bookings_list.php';
  static var bookedTicketDetailsURL = '$appendURL/event_booking_details.php';
  static var stateCodesURL = '$appendURL/states.php';
  static var orderIdForPaymentURL = '$appendURL/cashfree/place_order.php';
  static var paymentStatusURL = '$appendURL/cashfree/payment_status.php';

  //SPIRIT
  static var spiritCategoryURL = '$appendURL/user_category.php';
  static var spiritPostsURL = '$appendURL/spirit.php';
  static var createSpiritPostURL = '$appendURL/add_user_posts.php';
  static var reportSpiritPostURL = '$appendURL/post_report.php';
  static var likeSpiritURL = '$appendURL/user_likes.php';
  static var commentsListSpiritURL = '$appendURL/comment_list.php';
  static var postCommentSpiritURL = '$appendURL/send_comment.php';
  static var deleteCommentSpiritURL = '$appendURL/delete_user_comment.php';
  static var deleteSpiritURL = '$appendURL/delete_post.php';

  //MUSIC
  static var musicListURL = '$appendURL/music.php';
  static var tipsListURL = '$appendURL/admin_stories.php';

  //PROFILE
  static var userProfileURL = '$appendURL/user_profile.php';
  static var userProfileUpdateURL = '$appendURL/user_profile_update.php';
  static var blockedUsersListURL = '$appendURL/blocked_user_list.php';
  static var unblockUserURL = '$appendURL/block_account.php';
  static var deleteUserURL = '$appendURL/block_account.php';
  static var userSpiritListURL = '$appendURL/user_spirits.php';

  //CHAT
  static var selectRandomUserURL = '$appendURL/select_random_user.php';
  static var randomFriendsURL = '$appendURL/random_friends_list.php';
  static var randomFriendsChatListURL = '$appendURL/random_user_chatting_list.php';
  static var randomFriendsSendChatURL = '$appendURL/user_chatting.php';
  static var sendFriendRequestURL = '$appendURL/send_friend_request.php';
  static var chatReportURL = '$appendURL/user_user_report.php';
  static var deleteChatMessageURL = '$appendURL/delete_chat_message.php';
  static var clearChatFriendRandomURL = '$appendURL/clear_chat.php';

  static var friendsListURL = '$appendURL/confirm_friends_list.php';
  static var friendsChatListURL = '$appendURL/confirm_friends_chatting_list.php';
  static var friendsSendChatURL = '$appendURL/confirm_friends_user_chatting.php';
  static var friendRequestsListURL = '$appendURL/friend_request_list.php';
  static var acceptFriendRequestURL = '$appendURL/accept_friend_request.php';

  static var createGroupURL = '$appendURL/create_group.php';
  static var groupListURL = '$appendURL/group_list.php';
  static var groupChatsListURL = '$appendURL/group_chatting_list.php';
  static var groupSendChatURL = '$appendURL/group_chatting.php';
  static var groupDetailsURL = '$appendURL/group_details.php';
  static var joinGroupURL = '$appendURL/join_group.php';
  static var deleteForMeURL = '$appendURL/delete_goup_chat_message.php';
  static var deleteForEveryoneURL = '$appendURL/delete_goup_chat_message.php';
  static var clearChatURL = '$appendURL/clear_group_chat_messages.php';

  //FIREBASE TOKEN
  static var fireBaseToken = '$appendURL/token_update.php';

  //https://openct.co/admin/api2/group_details.php?group_id=1

  //NOTIFICATION
  static var notificationCountURL = '$appendURL/notification_count.php';
  static var notificationListURL = '$appendURL/notification_list.php';
  static var notificationStatusUpdateURL = '$appendURL/notification_statusupdate.php';

  //MISC
  static var privacyPolicy = 'https://openct.co/privacy_policy.php';
  static var aboutUs = 'https://openct.co/contact_us.php';
  static var termsAndConditions = 'https://openct.co/terma_conditions.php';

}