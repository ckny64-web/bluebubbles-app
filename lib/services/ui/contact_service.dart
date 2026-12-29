import 'dart:convert';

import 'package:bluebubbles/helpers/helpers.dart';
import 'package:bluebubbles/database/models.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:bluebubbles/utils/logger/logger.dart';
import 'package:bluebubbles/utils/string_utils.dart';
import 'package:fast_contacts/fast_contacts.dart' hide Contact, StructuredName;
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

ContactsService cs = Get.isRegistered<ContactsService>() ? Get.find<ContactsService>() : Get.put(ContactsService());

class ContactsService extends GetxService {
  final tag = "ContactsService";
  /// The master list of contact objects
  List<Contact> contacts = [];

  bool _hasContactAccess = false;

  Future<bool> get hasContactAccess async {
    if (_hasContactAccess) return true;

    _hasContactAccess = await canAccessContacts();
    return _hasContactAccess;
  }

  Future<void> init() async {
    // Load the contact access state
    await hasContactAccess;

    await fetchNetworkContacts();
  }

  Future<bool> canAccessContacts() async {
    int versionCode = (await ss.getServerDetails()).item4;
    return versionCode >= 42;
  }

  Future<List<List<int>>> refreshContacts() async {
    if (!(await hasContactAccess)) return [];

    final startTime = DateTime.now().millisecondsSinceEpoch;
    List<Contact> _contacts = [];
    final changedIds = <List<int>>[<int>[], <int>[]];

    _contacts = await fetchAllContacts();

    // load stored handles
    final List<Handle> handles = [];
    handles.addAll(chats.webCachedHandles);
    // get formatted addresses
    for (Handle h in handles) {
      if (!h.address.contains("@") && h.formattedAddress == null) {
        h.formattedAddress = await formatPhoneNumber(h.address);
      }
    }
    // match handles to contacts and save match
    final handlesToSearch = List<Handle>.from(handles);
    for (Contact c in _contacts) {
      final handles = matchContactToHandles(c, handlesToSearch);
      final addressesAndServices = handles.map((e) => e.uniqueAddressAndService).toList();
      if (handles.isNotEmpty) {
        handlesToSearch.removeWhere((e) => addressesAndServices.contains(e.uniqueAddressAndService));

        // we have changes if the handle doesn't have an associated contact,
        // even if there were no contact changes in the first place
        final matches = handles.where((e) => addressesAndServices.contains(e.uniqueAddressAndService));
        for (Handle h in matches) {
          h.webContact = c;
          continue;
        }
      }
    }
    // dummy to make the full contacts UI refresh happen on web
    changedIds.last.add(handles.length);
    contacts = _contacts;
    for (Chat c in chats.chats) {
      c.webSyncParticipants();
    }
    chats.chats.refresh();

    final endTime = DateTime.now().millisecondsSinceEpoch;
    Logger.debug("Contact refresh took ${endTime - startTime} ms");

    // only return contacts if things changed (or on web)
    return changedIds;
  }

  Future<List<Contact>> fetchAllContacts() async {
    final _contacts = <Contact>[];

    int startTime = DateTime.now().millisecondsSinceEpoch;
    _contacts.addAll(await fetchNetworkContacts());
    int endTime = DateTime.now().millisecondsSinceEpoch;
    Logger.debug("Contacts fetched in ${endTime - startTime} ms");

    return _contacts;
  }

  Future<Uint8List?> getContactAvatar(String id) async {
    Uint8List? avatar;

    try {
      avatar = await FastContacts.getContactImage(id, size: ContactImageSize.fullSize);
    } catch (e) {
      Logger.warn("Failed to get full size avatar for ID, $id!", error: e);
    }

    if (avatar == null) {
      try {
        avatar = await FastContacts.getContactImage(id);
      } catch (e) {
        Logger.warn("Failed to get small size avatar for ID, $id!", error: e);
      }
    }

    return avatar;
  }

  void completeContactsRefresh(List<Contact> refreshedContacts, {List<List<int>>? reloadUI}) {
    if (refreshedContacts.isNotEmpty) {
      contacts = refreshedContacts;
      if (reloadUI != null) {
        eventDispatcher.emit('update-contacts', reloadUI);
      }
    }
  }

  List<Handle> matchContactToHandles(Contact c, List<Handle> handles) {
    final numericPhones = c.phones.map((e) => e.numericOnly()).toList();
    List<Handle> handleMatches = [];
    // multiply phones by 3 because a phone can be matched to iMessage / SMS / Android SMS
    int maxResults = c.phones.length * 3 + c.emails.length;
    for (Handle h in handles) {
      // Match emails
      if (h.address.contains("@") && c.emails.contains(h.address)) {
        handleMatches.add(h);
        continue;
      }

      final numericAddress = h.address.numericOnly();

      // Match phone numbers (exact)
      if (c.phones.contains(numericAddress)) {
        handleMatches.add(h);
        continue;
      }

      // try to match last 15 - 7 digits
      for (String p in numericPhones) {
        // remove leading zeros which indicate "same country"
        final leadingZerosRemoved = int.tryParse(p)?.toString() ?? p;
        final matchLengths = [15, 14, 13, 12, 11, 10, 9, 8, 7];
        if (matchLengths.contains(leadingZerosRemoved.length) && numericAddress.endsWith(leadingZerosRemoved)) {
          handleMatches.add(h);
          continue;
        }
      }

      if (handleMatches.length >= maxResults) break;
    }

    return handleMatches;
  }

  Contact? matchHandleToContact(Handle h) {
    if (!_hasContactAccess) return null;

    Contact? contact;
    final numericAddress = h.address.numericOnly();
    for (Contact c in contacts) {
      final numericPhones = c.phones.map((e) => e.numericOnly()).toList();
      if (h.address.contains("@") && c.emails.contains(h.address)) {
        contact = c;
        break;
      } else {
        // if address is direct match
        if (c.phones.contains(numericAddress)) {
          contact = c;
          break;
        }
        // try to match last 11 - 7 digits
        for (String p in numericPhones) {
          final matchLengths = [15, 14, 13, 12, 11, 10, 9, 8, 7];
          if (matchLengths.contains(p.length) && numericAddress.endsWith(p)) {
            contact = c;
            break;
          }
        }
        if (contact != null) break;
      }
    }
    return contact;
  }

  Contact? getContact(String address) {
    final tempHandle = Handle(
      address: address
    );
    return matchHandleToContact(tempHandle);
  }

  Future<List<Contact>> fetchNetworkContacts({Function(String)? logger}) async {
    final networkContacts = <Contact>[];
    // refresh UI on web without waiting for avatars
    logger?.call("Fetching contacts (no avatars)...");
    try {
      final response = await http.contacts();

      if (response.statusCode == 200 && !isNullOrEmpty(response.data['data'])) {
        logger?.call("Found contacts!");

        for (Map<String, dynamic> map in response.data['data']) {
          final displayName = getDisplayName(map['displayName'], map['firstName'], map['lastName']);
          final emails = (map['emails'] as List<dynamic>? ?? []).map((e) => e['address'].toString()).toList();
          final phones = (map['phoneNumbers'] as List<dynamic>? ?? []).map((e) => e['address'].toString()).toList();
          logger?.call("Parsing contact: $displayName");
          networkContacts.add(Contact(
            id: (map['id'] ?? (phones.isNotEmpty ? phones : emails)).toString(),
            displayName: displayName,
            emails: emails,
            phones: phones,
          ));
        }
      } else {
        logger?.call("No contacts found!");
      }
      logger?.call("Finished contacts sync (no avatars)");
    } catch (e, s) {
      logger?.call("Got exception: $e");
      logger?.call(s.toString());
    }
    final handlesToSearch = List<Handle>.from(chats.webCachedHandles);
    for (Contact c in contacts) {
      final handles = matchContactToHandles(c, handlesToSearch);
      final addressesAndServices = handles.map((e) => e.uniqueAddressAndService).toList();
      if (handles.isNotEmpty) {
        handlesToSearch.removeWhere((e) => addressesAndServices.contains(e.uniqueAddressAndService));
        for (Handle h in handles) {
          if (addressesAndServices.contains(h.uniqueAddressAndService)) {
            h.webContact = c;
          }
        }
      }
    }
    eventDispatcher.emit('update-contacts', null);

    logger?.call("Fetching contacts (with avatars)...");
    try {
      final response = await http.contacts(withAvatars: true);

      if (!isNullOrEmpty(response.data['data'])) {
        logger?.call("Found contacts!");
        for (Map<String, dynamic> map in response.data['data'].where((e) => !isNullOrEmpty(e['avatar']))) {
          final displayName = getDisplayName(map['displayName'], map['firstName'], map['lastName']);
          logger?.call("Adding avatar for contact: $displayName");
          final emails = (map['emails'] as List<dynamic>? ?? []).map((e) => e['address'].toString()).toList();
          final phones = (map['phoneNumbers'] as List<dynamic>? ?? []).map((e) => e['address'].toString()).toList();
          for (Contact contact in networkContacts) {
            bool match = contact.id == (map['id'] ?? (phones.isNotEmpty ? phones : emails)).toString();

            // Ensure contact first name matches to avoid issues with shared numbers (landlines)
            if (!match && map['firstName'] != null && !contact.displayName.startsWith(map['firstName'])) continue;

            List<String> addresses = [...contact.phones, ...contact.emails];
            List<String> _addresses = [...phones, ...emails];
            for (String a in addresses) {
              if (match) {
                break;
              }
              String? formatA = a.contains("@") ? a.toLowerCase() : await formatPhoneNumber(cleansePhoneNumber(a));
              if (formatA.isEmpty) continue;
              for (String _a in _addresses) {
                String? _formatA = _a.contains("@") ? _a.toLowerCase() : await formatPhoneNumber(cleansePhoneNumber(_a));
                if (formatA == _formatA) {
                  match = true;
                  break;
                }
              }
            }

            if (match && contact.avatar == null) {
              contact.avatar = base64Decode(map['avatar'].toString());
            }
          }
        }
      } else {
        logger?.call("No contacts found!");
      }
      logger?.call("Finished contacts sync (with avatars)");
    } catch (e, s) {
      logger?.call("Got exception: $e");
      logger?.call(s.toString());
    }
    return networkContacts;
  }
}
