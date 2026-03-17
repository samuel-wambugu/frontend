import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../providers/app_language_provider.dart';

class AppText {
  static const Map<String, Map<String, String>> _dict = {
    'app_title': {
      'en': 'GBV Safety App',
      'sw': 'Programu ya Usalama wa GBV',
    },
    'splash_subtitle': {
      'en': 'Your safety, our priority',
      'sw': 'Usalama wako ni kipaumbele chetu',
    },
    'safety_dashboard': {
      'en': 'Safety Dashboard',
      'sw': 'Dashibodi ya Usalama',
    },
    'quick_actions': {
      'en': 'Quick Actions',
      'sw': 'Vitendo vya Haraka',
    },
    'safety_status': {
      'en': 'Safety Status',
      'sw': 'Hali ya Usalama',
    },
    'safety_assistant': {
      'en': 'Safety Assistant',
      'sw': 'Msaidizi wa Usalama',
    },
    'report_incident': {
      'en': 'Report Incident',
      'sw': 'Ripoti Tukio',
    },
    'incident_history': {
      'en': 'Incident History',
      'sw': 'Historia ya Matukio',
    },
    'safe_checkin': {
      'en': 'Safe Check-In',
      'sw': 'Ukaguzi wa Usalama',
    },
    'safe_checkins': {
      'en': 'Safe Check-Ins',
      'sw': 'Ukaguzi wa Usalama',
    },
    'live_safety_session': {
      'en': 'Live Session',
      'sw': 'Kipindi cha Moja kwa Moja',
    },
    'live_safety_sessions': {
      'en': 'Live Safety Sessions',
      'sw': 'Vipindi vya Usalama vya Moja kwa Moja',
    },
    'voice_recording': {
      'en': 'Voice Recording',
      'sw': 'Rekodi ya Sauti',
    },
    'emergency_contacts': {
      'en': 'Emergency Contacts',
      'sw': 'Anwani za Dharura',
    },
    'emergency_mode': {
      'en': 'EMERGENCY MODE',
      'sw': 'HALI YA DHARURA',
    },
    'send_alert_now': {
      'en': 'SEND ALERT NOW',
      'sw': 'TUMA TAHADHARI SASA',
    },
    'cancel': {
      'en': 'Cancel',
      'sw': 'Ghairi',
    },
    'profile': {
      'en': 'Profile',
      'sw': 'Wasifu',
    },
    'language': {
      'en': 'Language',
      'sw': 'Lugha',
    },
    'settings': {
      'en': 'Settings',
      'sw': 'Mipangilio',
    },
    'help_support': {
      'en': 'Help & Support',
      'sw': 'Msaada',
    },
    'about': {
      'en': 'About',
      'sw': 'Kuhusu',
    },
    'logout': {
      'en': 'Logout',
      'sw': 'Toka',
    },
    'login': {
      'en': 'Login',
      'sw': 'Ingia',
    },
    'register': {
      'en': 'Register',
      'sw': 'Jisajili',
    },
    'welcome_back': {
      'en': 'Welcome Back',
      'sw': 'Karibu Tena',
    },
    'create_account': {
      'en': 'Create Account',
      'sw': 'Fungua Akaunti',
    },
    'dont_have_account': {
      'en': 'Don\'t have an account? Register',
      'sw': 'Huna akaunti? Jisajili',
    },
    'username': {
      'en': 'Username',
      'sw': 'Jina la mtumiaji',
    },
    'email': {
      'en': 'Email',
      'sw': 'Barua pepe',
    },
    'phone_number_optional': {
      'en': 'Phone Number (Optional)',
      'sw': 'Namba ya Simu (Si lazima)',
    },
    'password': {
      'en': 'Password',
      'sw': 'Nenosiri',
    },
    'confirm_password': {
      'en': 'Confirm Password',
      'sw': 'Thibitisha Nenosiri',
    },
    'report_incident_title': {
      'en': 'Report Incident',
      'sw': 'Ripoti Tukio',
    },
    'incident_title': {
      'en': 'Incident title',
      'sw': 'Kichwa cha tukio',
    },
    'description': {
      'en': 'Description',
      'sw': 'Maelezo',
    },
    'location_description_optional': {
      'en': 'Location description (optional)',
      'sw': 'Maelezo ya eneo (si lazima)',
    },
    'severity': {
      'en': 'Severity',
      'sw': 'Uzito',
    },
    'report_anonymously': {
      'en': 'Report anonymously',
      'sw': 'Ripoti bila kujitambulisha',
    },
    'allow_public_incident': {
      'en': 'Allow this incident to be public',
      'sw': 'Ruhusu tukio hili lionekane hadharani',
    },
    'submitting': {
      'en': 'Submitting...',
      'sw': 'Inatuma...',
    },
    'submit_and_triage': {
      'en': 'Submit and Triage',
      'sw': 'Tuma na Changanua',
    },
    'incident_history_title': {
      'en': 'Incident History',
      'sw': 'Historia ya Matukio',
    },
    'run_ai_triage': {
      'en': 'Run AI Triage',
      'sw': 'Endesha Uchambuzi wa AI',
    },
    'triage_history': {
      'en': 'Triage History',
      'sw': 'Historia ya Uchambuzi',
    },
    'no_ai_audits': {
      'en': 'No AI audits yet.',
      'sw': 'Hakuna kumbukumbu za AI bado.',
    },
    'no_incidents': {
      'en': 'No incidents reported yet.',
      'sw': 'Hakuna matukio yaliyoripotiwa bado.',
    },
    'emergency_contacts_placeholder': {
      'en': 'Emergency Contacts - To be implemented',
      'sw': 'Anwani za Dharura - Bado zinatengenezwa',
    },
    'voice_recording_placeholder': {
      'en': 'Voice Recording Screen - To be implemented',
      'sw': 'Skrini ya Rekodi ya Sauti - Bado inatengenezwa',
    },
    'voice_recording_help': {
      'en': 'Record audio and send it for emergency keyword detection.',
      'sw': 'Rekodi sauti na itume kwa utambuzi wa maneno ya dharura.',
    },
    'voice_start_recording': {
      'en': 'Start Recording',
      'sw': 'Anza Kurekodi',
    },
    'voice_stop_and_send': {
      'en': 'Stop and Send',
      'sw': 'Simamisha na Tuma',
    },
    'voice_recent_recordings': {
      'en': 'Recent Recordings',
      'sw': 'Rekodi za Hivi Karibuni',
    },
    'voice_no_recordings': {
      'en': 'No recordings yet.',
      'sw': 'Bado hakuna rekodi.',
    },
    'voice_permission_required': {
      'en': 'Microphone permission is required.',
      'sw': 'Ruhusa ya kipaza sauti inahitajika.',
    },
    'voice_start_failed': {
      'en': 'Failed to start recording.',
      'sw': 'Imeshindikana kuanza kurekodi.',
    },
    'voice_upload_success': {
      'en': 'Recording uploaded successfully.',
      'sw': 'Rekodi imetumwa kikamilifu.',
    },
    'voice_upload_failed': {
      'en': 'Failed to upload recording.',
      'sw': 'Imeshindikana kutuma rekodi.',
    },
    'voice_load_failed': {
      'en': 'Failed to load recordings.',
      'sw': 'Imeshindikana kupakia rekodi.',
    },
    'voice_status_processed': {
      'en': 'Processed',
      'sw': 'Imeshughulikiwa',
    },
    'voice_status_processing': {
      'en': 'Processing',
      'sw': 'Inashughulikiwa',
    },
    'voice_status_emergency': {
      'en': 'Emergency detected',
      'sw': 'Dharura imegunduliwa',
    },
    'voice_unknown_time': {
      'en': 'Unknown time',
      'sw': 'Muda haujulikani',
    },
    'settings_title': {
      'en': 'Settings',
      'sw': 'Mipangilio',
    },
    'theme_mode': {
      'en': 'Theme Mode',
      'sw': 'Mwonekano wa Rangi',
    },
    'theme_system': {
      'en': 'System',
      'sw': 'Mfumo',
    },
    'theme_light': {
      'en': 'Light',
      'sw': 'Mwanga',
    },
    'theme_dark': {
      'en': 'Dark',
      'sw': 'Giza',
    },
    'hotline_number': {
      'en': 'Hotline Number',
      'sw': 'Namba ya Msaada',
    },
    'notifications': {
      'en': 'Notifications',
      'sw': 'Arifa',
    },
    'push_notifications': {
      'en': 'Push Notifications',
      'sw': 'Arifa za Simu',
    },
    'safety_updates': {
      'en': 'Safety updates and reminders',
      'sw': 'Taarifa za usalama na vikumbusho',
    },
    'save': {
      'en': 'Save',
      'sw': 'Hifadhi',
    },
    'saved': {
      'en': 'Saved',
      'sw': 'Imehifadhiwa',
    },
    'authorities_map': {
      'en': 'Nearby Authorities',
      'sw': 'Mamlaka za Karibu',
    },
    'authorities_list': {
      'en': 'Authorities List',
      'sw': 'Orodha ya Mamlaka',
    },
    'open_settings': {
      'en': 'Open Settings',
      'sw': 'Fungua Mipangilio',
    },
    'authorities_action': {
      'en': 'Nearby Authorities',
      'sw': 'Mamlaka za Karibu',
    },
    'emergency_broadcast_description': {
      'en':
          'Your alert will be shared with emergency contacts, app safety owners, nearby authorities, and other app users that can receive emergency broadcasts.',
      'sw':
          'Tahadhari yako itashirikiwa kwa mawasiliano ya dharura, wamiliki wa usalama wa programu, mamlaka za karibu, na watumiaji wengine wanaoweza kupokea tahadhari za dharura.',
    },
    'contact_ai_owner': {
      'en': 'Contact AI Owner',
      'sw': 'Wasiliana na Mmiliki wa AI',
    },
    'contact_owner_default_message': {
      'en': 'I need help from the app safety owner.',
      'sw': 'Nahitaji msaada kutoka kwa mmiliki wa usalama wa programu.',
    },
    'contact_owner_success': {
      'en': 'Owner assistance request sent',
      'sw': 'Ombi la msaada kwa mmiliki limetumwa',
    },
    'contact_owner_failed': {
      'en': 'Failed to contact AI owner',
      'sw': 'Imeshindikana kuwasiliana na mmiliki wa AI',
    },
    'owner_inbox': {
      'en': 'Owner Inbox',
      'sw': 'Kikasha cha Mmiliki',
    },
    'owner_inbox_thread': {
      'en': 'Conversation',
      'sw': 'Mazungumzo',
    },
    'owner_inbox_empty': {
      'en': 'No owner conversations yet.',
      'sw': 'Bado hakuna mazungumzo na mmiliki.',
    },
    'owner_inbox_load_failed': {
      'en': 'Failed to load owner inbox',
      'sw': 'Imeshindikana kupakia kikasha cha mmiliki',
    },
    'owner_inbox_reply_hint': {
      'en': 'Type your reply',
      'sw': 'Andika jibu lako',
    },
    'owner_inbox_reply_failed': {
      'en': 'Failed to send reply',
      'sw': 'Imeshindikana kutuma jibu',
    },
    'owner_inbox_manage_failed': {
      'en': 'Failed to update thread',
      'sw': 'Imeshindikana kusasisha mazungumzo',
    },
    'owner_inbox_new_reply': {
      'en': 'New owner inbox reply received.',
      'sw': 'Jibu jipya la kikasha cha mmiliki limepokelewa.',
    },
    'open_thread': {
      'en': 'Open Thread',
      'sw': 'Fungua Mazungumzo',
    },
    'thread_closed_reply_blocked': {
      'en': 'This thread is closed. Reopen it to send new replies.',
      'sw': 'Mazungumzo haya yamefungwa. Yafungue tena ili kutuma majibu.',
    },
    'close_thread': {
      'en': 'Close Thread',
      'sw': 'Funga Mazungumzo',
    },
    'reopen_thread': {
      'en': 'Reopen Thread',
      'sw': 'Fungua Tena Mazungumzo',
    },
    'reassign_thread': {
      'en': 'Reassign',
      'sw': 'Peana Upya',
    },
    'unassign_owner': {
      'en': 'Unassign owner',
      'sw': 'Ondoa mmiliki aliyepangwa',
    },
    'unread': {
      'en': 'Unread',
      'sw': 'Hazijasomwa',
    },
    'no_unread': {
      'en': 'No unread',
      'sw': 'Hakuna zisizosomwa',
    },
    'requested_by': {
      'en': 'Requested by',
      'sw': 'Imeombwa na',
    },
    'assigned_owner': {
      'en': 'Assigned owner',
      'sw': 'Mmiliki aliyepewa',
    },
    'with_label': {
      'en': 'With',
      'sw': 'Na',
    },
    'chat_history_cleared': {
      'en': 'Chat history cleared.',
      'sw': 'Historia ya mazungumzo imefutwa.',
    },
    'no_checkins': {
      'en': 'No check-ins scheduled yet.',
      'sw': 'Hakuna ukaguzi wa usalama uliopangwa bado.',
    },
    'checkin_title': {
      'en': 'Check-in title',
      'sw': 'Kichwa cha ukaguzi',
    },
    'checkin_note': {
      'en': 'Note',
      'sw': 'Ujumbe',
    },
    'checkin_destination': {
      'en': 'Destination',
      'sw': 'Unakoenda',
    },
    'checkin_schedule_minutes': {
      'en': 'Minutes from now',
      'sw': 'Dakika kutoka sasa',
    },
    'checkin_grace_minutes': {
      'en': 'Grace minutes',
      'sw': 'Dakika za kusubiri',
    },
    'schedule_checkin': {
      'en': 'Schedule check-in',
      'sw': 'Panga ukaguzi',
    },
    'complete_checkin': {
      'en': 'Complete',
      'sw': 'Kamilisha',
    },
    'cancel_checkin': {
      'en': 'Cancel check-in',
      'sw': 'Ghairi ukaguzi',
    },
    'scheduled': {
      'en': 'Scheduled',
      'sw': 'Umepangwa',
    },
    'completed': {
      'en': 'Completed',
      'sw': 'Umekamilika',
    },
    'missed': {
      'en': 'Missed',
      'sw': 'Umechelewa',
    },
    'checkin_created': {
      'en': 'Check-in scheduled successfully.',
      'sw': 'Ukaguzi wa usalama umepangwa vizuri.',
    },
    'checkin_completed': {
      'en': 'Check-in completed.',
      'sw': 'Ukaguzi umekamilika.',
    },
    'checkin_cancelled': {
      'en': 'Check-in cancelled.',
      'sw': 'Ukaguzi umeghairiwa.',
    },
    'checkin_failed': {
      'en': 'Could not update check-in.',
      'sw': 'Imeshindikana kusasisha ukaguzi.',
    },
    'no_live_sessions': {
      'en': 'No live sessions yet.',
      'sw': 'Hakuna kipindi cha moja kwa moja bado.',
    },
    'start_live_session': {
      'en': 'Start live session',
      'sw': 'Anza kipindi cha moja kwa moja',
    },
    'session_title': {
      'en': 'Session title',
      'sw': 'Kichwa cha kipindi',
    },
    'session_note': {
      'en': 'Session note',
      'sw': 'Ujumbe wa kipindi',
    },
    'session_destination': {
      'en': 'Destination',
      'sw': 'Unakoenda',
    },
    'session_duration_minutes': {
      'en': 'Session duration (minutes)',
      'sw': 'Muda wa kipindi (dakika)',
    },
    'session_interval_minutes': {
      'en': 'Check-in interval (minutes)',
      'sw': 'Muda wa ukaguzi (dakika)',
    },
    'session_started': {
      'en': 'Live session started.',
      'sw': 'Kipindi cha moja kwa moja kimeanza.',
    },
    'session_update_failed': {
      'en': 'Could not update live session.',
      'sw': 'Imeshindikana kusasisha kipindi.',
    },
    'session_pinged': {
      'en': 'Session updated with a check-in ping.',
      'sw': 'Kipindi kimesasishwa kwa ping ya ukaguzi.',
    },
    'session_completed': {
      'en': 'Live session completed.',
      'sw': 'Kipindi kimekamilika.',
    },
    'session_cancelled': {
      'en': 'Live session cancelled.',
      'sw': 'Kipindi kimeghairiwa.',
    },
    'ping_now': {
      'en': 'Ping now',
      'sw': 'Ping sasa',
    },
    'complete_session': {
      'en': 'Complete session',
      'sw': 'Kamilisha kipindi',
    },
    'cancel_session': {
      'en': 'Cancel session',
      'sw': 'Ghairi kipindi',
    },
    'expires': {
      'en': 'Expires',
      'sw': 'Inaisha',
    },
    'validation_session_title_required': {
      'en': 'Please enter a session title',
      'sw': 'Tafadhali weka kichwa cha kipindi',
    },
    'validation_checkin_title_required': {
      'en': 'Please enter a check-in title',
      'sw': 'Tafadhali weka kichwa cha ukaguzi',
    },
    'clear_history': {
      'en': 'Clear history',
      'sw': 'Futa historia',
    },
    'export_history': {
      'en': 'Export history',
      'sw': 'Hamisha historia',
    },
    'history_export_empty': {
      'en': 'No chat history to export.',
      'sw': 'Hakuna historia ya mazungumzo ya kuhamisha.',
    },
    'history_export_title': {
      'en': 'GBV Safety Assistant History',
      'sw': 'Historia ya Msaidizi wa Usalama wa GBV',
    },
    'validation_username_required': {
      'en': 'Please enter your username',
      'sw': 'Tafadhali weka jina la mtumiaji',
    },
    'validation_password_required': {
      'en': 'Please enter your password',
      'sw': 'Tafadhali weka nenosiri',
    },
    'validation_email_required': {
      'en': 'Please enter your email',
      'sw': 'Tafadhali weka barua pepe',
    },
    'validation_email_invalid': {
      'en': 'Please enter a valid email',
      'sw': 'Tafadhali weka barua pepe sahihi',
    },
    'validation_username_register_required': {
      'en': 'Please enter a username',
      'sw': 'Tafadhali weka jina la mtumiaji',
    },
    'validation_password_min': {
      'en': 'Password must be at least 8 characters',
      'sw': 'Nenosiri lazima liwe na angalau herufi 8',
    },
    'validation_password_mismatch': {
      'en': 'Passwords do not match',
      'sw': 'Nenosiri halifanani',
    },
    'validation_incident_title_required': {
      'en': 'Please provide a title',
      'sw': 'Tafadhali toa kichwa',
    },
    'validation_incident_description_required': {
      'en': 'Please describe the incident',
      'sw': 'Tafadhali eleza tukio',
    },
    'status': {
      'en': 'Status',
      'sw': 'Hali',
    },
    'ai_urgency': {
      'en': 'AI urgency',
      'sw': 'Uharaka wa AI',
    },
    'ai_risk': {
      'en': 'AI risk',
      'sw': 'Hatari ya AI',
    },
    'audit': {
      'en': 'Audit',
      'sw': 'Kumbukumbu',
    },
    'incident_submitted': {
      'en': 'Incident Submitted',
      'sw': 'Tukio Limetumwa',
    },
    'urgency': {
      'en': 'Urgency',
      'sw': 'Uharaka',
    },
    'risk_score': {
      'en': 'Risk score',
      'sw': 'Kiwango cha hatari',
    },
    'audit_id': {
      'en': 'Audit ID',
      'sw': 'Kitambulisho cha kumbukumbu',
    },
    'recommended_actions': {
      'en': 'Recommended actions',
      'sw': 'Hatua zinazopendekezwa',
    },
    'close': {
      'en': 'Close',
      'sw': 'Funga',
    },
    'login_failed': {
      'en': 'Login failed',
      'sw': 'Kuingia kumeshindikana',
    },
    'registration_successful': {
      'en': 'Registration successful! Please login.',
      'sw': 'Usajili umefanikiwa! Tafadhali ingia.',
    },
    'registration_failed': {
      'en': 'Registration failed',
      'sw': 'Usajili umeshindikana',
    },
    'home_banner_title': {
      'en': 'You are not alone',
      'sw': 'Hauko peke yako',
    },
    'home_banner_subtitle': {
      'en':
          'Use quick safety actions, report incidents, and get instant guidance from the Safety Assistant.',
      'sw':
          'Tumia vitendo vya haraka vya usalama, ripoti matukio, na pata mwongozo wa papo hapo kutoka kwa Msaidizi wa Usalama.',
    },
    'emergency_button_title': {
      'en': 'EMERGENCY',
      'sw': 'DHARURA',
    },
    'emergency_button_subtitle': {
      'en': 'Tap to send emergency alert',
      'sw': 'Gusa kutuma tahadhari ya dharura',
    },
    'view_location': {
      'en': 'View Location',
      'sw': 'Angalia Eneo',
    },
    'location_tracking': {
      'en': 'Location Tracking',
      'sw': 'Ufuatiliaji wa Eneo',
    },
    'sensor_monitoring': {
      'en': 'Sensor Monitoring',
      'sw': 'Ufuatiliaji wa Sensa',
    },
    'active': {
      'en': 'Active',
      'sw': 'Imewashwa',
    },
    'inactive': {
      'en': 'Inactive',
      'sw': 'Imezimwa',
    },
    'failed_submit_incident': {
      'en': 'Failed to submit incident',
      'sw': 'Imeshindikana kutuma tukio',
    },
    'failed_load_incidents': {
      'en': 'Failed to load incidents',
      'sw': 'Imeshindikana kupakia matukio',
    },
    'ai_triage_failed': {
      'en': 'AI triage failed',
      'sw': 'Uchambuzi wa AI umeshindikana',
    },
    'ai_triage_result': {
      'en': 'AI Triage Result',
      'sw': 'Matokeo ya Uchambuzi wa AI',
    },
    'not_available': {
      'en': 'n/a',
      'sw': 'hakuna',
    },
    'severity_low': {
      'en': 'Low',
      'sw': 'Kidogo',
    },
    'severity_medium': {
      'en': 'Medium',
      'sw': 'Wastani',
    },
    'severity_high': {
      'en': 'High',
      'sw': 'Juu',
    },
    'severity_critical': {
      'en': 'Critical',
      'sw': 'Hatari Kubwa',
    },
    'severity_emergency': {
      'en': 'Emergency',
      'sw': 'Dharura',
    },
    'safety_assistant_intro': {
      'en':
          'Tell me what is happening, and I will share practical GBV safety steps.',
      'sw':
          'Nieleze kinachoendelea, nami nitashiriki hatua za vitendo za usalama wa GBV.',
    },
    'safety_tips_label': {
      'en': 'Tips:',
      'sw': 'Vidokezo:',
    },
    'immediate_steps_label': {
      'en': 'Immediate steps:',
      'sw': 'Hatua za haraka:',
    },
    'safety_assistant_input_hint': {
      'en': 'Describe your situation for safety tips...',
      'sw': 'Eleza hali yako upate vidokezo vya usalama...',
    },
    'safety_assistant_fetch_failed': {
      'en':
          'I could not fetch safety tips right now. If you are in danger, call emergency services and trigger the Emergency button immediately.',
      'sw':
          'Nimeshindwa kupata vidokezo vya usalama sasa hivi. Ukiwa hatarini, piga huduma za dharura na tumia kitufe cha Dharura mara moja.',
    },
    'safety_assistant_error': {
      'en': 'Safety assistant error',
      'sw': 'Hitilafu ya msaidizi wa usalama',
    },
    'hotline_call_failed': {
      'en': 'Could not call hotline',
      'sw': 'Imeshindikana kupiga namba ya msaada',
    },
    'nearest_authorities': {
      'en': 'Nearest authorities',
      'sw': 'Mamlaka za karibu',
    },
    'call_station': {
      'en': 'Call station',
      'sw': 'Piga kituo',
    },
    'directions': {
      'en': 'Directions',
      'sw': 'Maelekezo',
    },
    'open_map': {
      'en': 'Open map',
      'sw': 'Fungua ramani',
    },
    'distance_km': {
      'en': 'km away',
      'sw': 'km kutoka hapa',
    },
    'map_launch_failed': {
      'en': 'Could not open map directions.',
      'sw': 'Imeshindikana kufungua maelekezo ya ramani.',
    },
    'location_access_error': {
      'en': 'Could not read your location. Please allow location access.',
      'sw': 'Haikuweza kupata eneo lako. Tafadhali ruhusu huduma ya location.',
    },
    'you_are_here': {
      'en': 'You are here',
      'sw': 'Uko hapa',
    },
    'guest': {
      'en': 'Guest',
      'sw': 'Mgeni',
    },
    'case_timeline': {
      'en': 'Case Timeline',
      'sw': 'Mtiririko wa Kesi',
    },
    'risk_timeline': {
      'en': 'Risk Timeline',
      'sw': 'Mtiririko wa Hatari',
    },
    'case_journal': {
      'en': 'Case Journal',
      'sw': 'Jarida la Kesi',
    },
    'journal_note': {
      'en': 'Journal note',
      'sw': 'Dokezo la jarida',
    },
    'journal_tags': {
      'en': 'Tags (comma separated)',
      'sw': 'Lebo (tenganisha kwa koma)',
    },
    'risk_level': {
      'en': 'Risk level',
      'sw': 'Kiwango cha hatari',
    },
    'save_journal_entry': {
      'en': 'Save Journal Entry',
      'sw': 'Hifadhi Kumbukumbu ya Jarida',
    },
    'journal_saved': {
      'en': 'Journal entry saved.',
      'sw': 'Kumbukumbu ya jarida imehifadhiwa.',
    },
    'journal_save_failed': {
      'en': 'Could not save journal entry.',
      'sw': 'Imeshindikana kuhifadhi kumbukumbu ya jarida.',
    },
    'no_journal_entries': {
      'en': 'No journal entries yet.',
      'sw': 'Hakuna kumbukumbu za jarida bado.',
    },
    'no_timeline_events': {
      'en': 'No timeline events available yet.',
      'sw': 'Hakuna matukio ya mtiririko bado.',
    },
    'manage_trusted_circle': {
      'en': 'Manage Trusted Circle',
      'sw': 'Dhibiti Kundi la Kuaminika',
    },
    'trusted_circle_contacts': {
      'en': 'Trusted-Circle Contacts',
      'sw': 'Mawasiliano ya Kundi la Kuaminika',
    },
    'assign_trusted_circle': {
      'en': 'Assign Trusted Circle',
      'sw': 'Weka Kundi la Kuaminika',
    },
    'notify_trusted_circle': {
      'en': 'Notify Trusted Circle',
      'sw': 'Arifu Kundi la Kuaminika',
    },
    'trusted_circle_update_failed': {
      'en': 'Could not update trusted-circle contacts.',
      'sw': 'Imeshindikana kusasisha kundi la kuaminika.',
    },
    'trusted_circle_notify_failed': {
      'en': 'Could not notify trusted-circle contacts.',
      'sw': 'Imeshindikana kuarifu kundi la kuaminika.',
    },
    'no_emergency_contacts_available': {
      'en': 'No emergency contacts found. Add contacts first.',
      'sw': 'Hakuna mawasiliano ya dharura. Ongeza mawasiliano kwanza.',
    },
    'stealth_mode': {
      'en': 'Stealth Mode',
      'sw': 'Hali ya Kujificha',
    },
    'stealth_mode_hint': {
      'en': 'Use a neutral app appearance for discretion.',
      'sw': 'Tumia mwonekano wa kawaida kwa faragha zaidi.',
    },
    'hide_sensitive_content': {
      'en': 'Hide Sensitive Content',
      'sw': 'Ficha Maudhui Nyeti',
    },
    'hide_sensitive_content_hint': {
      'en': 'Mask incident notes and session details on screen.',
      'sw': 'Ficha maelezo ya tukio na kipindi kwenye skrini.',
    },
    'quick_exit': {
      'en': 'Quick Exit',
      'sw': 'Toka Haraka',
    },
    'quick_exit_hint': {
      'en': 'Enable one-tap exit to login screen.',
      'sw': 'Washa kutoka kwa mguso mmoja hadi skrini ya kuingia.',
    },
    'quick_hide_now': {
      'en': 'Quick Hide Now',
      'sw': 'Ficha Haraka Sasa',
    },
    'no_contacts_found': {
      'en': 'No emergency contacts yet.',
      'sw': 'Hakuna mawasiliano ya dharura bado.',
    },
    'contacts_load_failed': {
      'en': 'Could not load emergency contacts.',
      'sw': 'Imeshindikana kupakia mawasiliano ya dharura.',
    },
    'add_contact': {
      'en': 'Add Contact',
      'sw': 'Ongeza Mawasiliano',
    },
    'edit_contact': {
      'en': 'Edit Contact',
      'sw': 'Hariri Mawasiliano',
    },
    'delete_contact': {
      'en': 'Delete Contact',
      'sw': 'Futa Mawasiliano',
    },
    'set_primary_contact': {
      'en': 'Set As Primary',
      'sw': 'Weka Kama Kuu',
    },
    'contact_name': {
      'en': 'Name',
      'sw': 'Jina',
    },
    'contact_phone': {
      'en': 'Phone Number',
      'sw': 'Namba ya Simu',
    },
    'contact_email_optional': {
      'en': 'Email (optional)',
      'sw': 'Barua pepe (si lazima)',
    },
    'contact_relationship': {
      'en': 'Relationship',
      'sw': 'Uhusiano',
    },
    'contact_name_required': {
      'en': 'Please enter a name.',
      'sw': 'Tafadhali weka jina.',
    },
    'contact_phone_required': {
      'en': 'Please enter a phone number.',
      'sw': 'Tafadhali weka namba ya simu.',
    },
    'contact_relationship_required': {
      'en': 'Please enter a relationship.',
      'sw': 'Tafadhali weka uhusiano.',
    },
    'contact_save_failed': {
      'en': 'Could not save contact.',
      'sw': 'Imeshindikana kuhifadhi mawasiliano.',
    },
    'contact_delete_failed': {
      'en': 'Could not delete contact.',
      'sw': 'Imeshindikana kufuta mawasiliano.',
    },
    'contact_primary_failed': {
      'en': 'Could not set primary contact.',
      'sw': 'Imeshindikana kuweka mawasiliano kuu.',
    },
    'search_contacts': {
      'en': 'Search contacts',
      'sw': 'Tafuta mawasiliano',
    },
    'all_contacts': {
      'en': 'All',
      'sw': 'Wote',
    },
    'trusted_circle_tab': {
      'en': 'Trusted Circle',
      'sw': 'Kundi la Kuaminika',
    },
    'primary_contacts_tab': {
      'en': 'Primary',
      'sw': 'Kuu',
    },
    'no_contacts_match_filter': {
      'en': 'No contacts match this filter.',
      'sw': 'Hakuna mawasiliano yanayolingana na kichujio hiki.',
    },
    'confirm_delete_contact_title': {
      'en': 'Delete Contact?',
      'sw': 'Futa Mawasiliano?',
    },
    'confirm_delete_contact_message': {
      'en':
          'This will permanently remove the contact from your emergency list.',
      'sw': 'Hii itafuta kabisa mawasiliano kwenye orodha yako ya dharura.',
    },
    'confirm_set_primary_title': {
      'en': 'Set As Primary Contact?',
      'sw': 'Weka Kama Mawasiliano Kuu?',
    },
    'confirm_set_primary_message': {
      'en': 'This contact will become your main emergency contact.',
      'sw': 'Mawasiliano haya yatakuwa mawasiliano yako kuu ya dharura.',
    },
    'notify_all_trusted_circle': {
      'en': 'Notify All Trusted',
      'sw': 'Arifu Wote Wa Kuaminika',
    },
    'clear_trusted_circle_action': {
      'en': 'Clear Trusted Circle',
      'sw': 'Futa Kundi la Kuaminika',
    },
    'confirm_clear_trusted_circle_title': {
      'en': 'Clear Trusted Circle?',
      'sw': 'Futa Kundi la Kuaminika?',
    },
    'confirm_clear_trusted_circle_message': {
      'en': 'This will remove all contacts from your trusted circle.',
      'sw': 'Hii itaondoa mawasiliano yote kutoka kundi lako la kuaminika.',
    },
    'trusted_circle_bulk_notified': {
      'en': 'Trusted-circle notifications sent',
      'sw': 'Arifa za kundi la kuaminika zimetumwa',
    },
    'trusted_circle_bulk_notify_failed': {
      'en': 'Failed to notify trusted-circle contacts.',
      'sw': 'Imeshindikana kuarifu mawasiliano ya kundi la kuaminika.',
    },
    'trusted_circle_bulk_cleared': {
      'en': 'Trusted-circle contacts cleared',
      'sw': 'Mawasiliano ya kundi la kuaminika yameondolewa',
    },
    'trusted_circle_bulk_clear_failed': {
      'en': 'Failed to clear trusted-circle contacts.',
      'sw': 'Imeshindikana kufuta mawasiliano ya kundi la kuaminika.',
    },
  };

  static String text(BuildContext context, String key) {
    final languageProvider = Provider.of<AppLanguageProvider>(context);
    final code = languageProvider.languageCode;
    return textForCode(code, key);
  }

  static String textNoListen(BuildContext context, String key) {
    final languageProvider =
        Provider.of<AppLanguageProvider>(context, listen: false);
    final code = languageProvider.languageCode;
    return textForCode(code, key);
  }

  static String textForCode(String code, String key) {
    return _dict[key]?[code] ?? _dict[key]?['en'] ?? key;
  }
}
