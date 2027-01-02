import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskwarrior/app/modules/settings/controllers/settings_controller.dart';
import 'package:taskwarrior/app/utils/taskfunctions/profiles.dart';

void main() {
  group('SettingsController static helpers', () {
    group('hasValidTaskServerConfig', () {
      test('returns false for null', () {
        expect(SettingsController.hasValidTaskServerConfig(null), false);
      });

      test('returns false for empty string', () {
        expect(SettingsController.hasValidTaskServerConfig(''), false);
      });

      test('returns false for whitespace only', () {
        expect(SettingsController.hasValidTaskServerConfig('   \n\t  '), false);
      });

      test('returns false for unrelated keys', () {
        expect(SettingsController.hasValidTaskServerConfig('other.key=value\n'),
            false);
      });

      test('returns false for server only', () {
        expect(
            SettingsController.hasValidTaskServerConfig(
                'taskd.server=example.com:53589\n'),
            false);
      });

      test('returns false for credentials only', () {
        expect(
            SettingsController.hasValidTaskServerConfig(
                'taskd.credentials=org/user/key\n'),
            false);
      });

      test('returns false for server with whitespace', () {
        expect(
            SettingsController.hasValidTaskServerConfig(
                'taskd.server=   \ntaskd.credentials=org/user/key\n'),
            false);
      });

      test('returns false for credentials with whitespace', () {
        expect(
            SettingsController.hasValidTaskServerConfig(
                'taskd.server=example.com:53589\ntaskd.credentials=   \n'),
            false);
      });

      test('returns true when both present and non-empty', () {
        expect(
            SettingsController.hasValidTaskServerConfig(
                'taskd.server=example.com:53589\ntaskd.credentials=org/user/key\n'),
            true);
      });

      test('returns false on parse error', () {
        expect(
            SettingsController.hasValidTaskServerConfig(
                'invalid content without equals'),
            false);
      });
    });

    group('hasValidTaskChampionConfig', () {
      test('returns false when clientId is null', () {
        expect(SettingsController.hasValidTaskChampionConfig(null, 'secret'),
            false);
      });

      test('returns false when encryptionSecret is null', () {
        expect(SettingsController.hasValidTaskChampionConfig('client', null),
            false);
      });

      test('returns false when both are null', () {
        expect(
            SettingsController.hasValidTaskChampionConfig(null, null), false);
      });

      test('returns false when clientId is empty', () {
        expect(
            SettingsController.hasValidTaskChampionConfig('', 'secret'), false);
      });

      test('returns false when encryptionSecret is empty', () {
        expect(
            SettingsController.hasValidTaskChampionConfig('client', ''), false);
      });

      test('returns false when clientId is whitespace', () {
        expect(SettingsController.hasValidTaskChampionConfig('   ', 'secret'),
            false);
      });

      test('returns false when encryptionSecret is whitespace', () {
        expect(SettingsController.hasValidTaskChampionConfig('client', '   '),
            false);
      });

      test('returns true when both are non-empty', () {
        expect(
            SettingsController.hasValidTaskChampionConfig(
                'client123', 'secret456'),
            true);
      });
    });

    group('hintKeyForMode', () {
      test('returns pleaseSetupTaskServer for TW2', () {
        expect(SettingsController.hintKeyForMode('TW2'), 'pleaseSetupTaskServer');
      });

      test('returns configureTaskchampion for TW3', () {
        expect(SettingsController.hintKeyForMode('TW3'), 'configureTaskchampion');
      });

      test('returns configureTaskchampion for TW3C', () {
        expect(SettingsController.hintKeyForMode('TW3C'), 'configureTaskchampion');
      });

      test('returns pleaseSetupTaskServer for null', () {
        expect(SettingsController.hintKeyForMode(null), 'pleaseSetupTaskServer');
      });

      test('returns pleaseSetupTaskServer for unknown mode', () {
        expect(SettingsController.hintKeyForMode('UNKNOWN'), 'pleaseSetupTaskServer');
      });

      test('returns pleaseSetupTaskServer for empty string', () {
        expect(SettingsController.hintKeyForMode(''), 'pleaseSetupTaskServer');
      });
    });
  });

  group('Sync Configuration - Profile-based checks', () {
    late Directory baseDir;
    late Profiles profiles;

    setUp(() {
      baseDir = Directory.systemTemp.createTempSync();
      profiles = Profiles(baseDir);
    });

    tearDown(() {
      baseDir.deleteSync(recursive: true);
    });

    test('TaskServer not configured when no .taskrc file exists', () {
      final profileId = profiles.addProfile();
      profiles.setCurrentProfile(profileId);
      final storage = profiles.getStorage(profileId);
      final contents = storage.taskrc.readTaskrc();
      expect(contents, isNull);
    });

    test('TaskServer not configured when .taskrc exists but has no taskd keys',
        () {
      final profileId = profiles.addProfile();
      profiles.setCurrentProfile(profileId);
      final storage = profiles.getStorage(profileId);
      storage.taskrc.addTaskrc('some.other.setting=value\n');
      final contents = storage.taskrc.readTaskrc();
      expect(contents, isNotNull);
      expect(SettingsController.hasValidTaskServerConfig(contents), false);
    });

    test('TaskServer not configured when only taskd.server present', () {
      final profileId = profiles.addProfile();
      profiles.setCurrentProfile(profileId);
      final storage = profiles.getStorage(profileId);
      storage.taskrc.addTaskrc('taskd.server=example.com:53589\n');
      final contents = storage.taskrc.readTaskrc();
      expect(contents, isNotNull);
      expect(SettingsController.hasValidTaskServerConfig(contents), false);
    });

    test('TaskServer not configured when only taskd.credentials present', () {
      final profileId = profiles.addProfile();
      profiles.setCurrentProfile(profileId);
      final storage = profiles.getStorage(profileId);
      storage.taskrc.addTaskrc('taskd.credentials=org/user/key\n');
      final contents = storage.taskrc.readTaskrc();
      expect(contents, isNotNull);
      expect(SettingsController.hasValidTaskServerConfig(contents), false);
    });

    test('TaskServer not configured when taskd.server is empty', () {
      final profileId = profiles.addProfile();
      profiles.setCurrentProfile(profileId);
      final storage = profiles.getStorage(profileId);
      storage.taskrc
          .addTaskrc('taskd.server=\ntaskd.credentials=org/user/key\n');
      final contents = storage.taskrc.readTaskrc();
      expect(contents, isNotNull);
      expect(SettingsController.hasValidTaskServerConfig(contents), false);
    });

    test('TaskServer not configured when taskd.server is whitespace', () {
      final profileId = profiles.addProfile();
      profiles.setCurrentProfile(profileId);
      final storage = profiles.getStorage(profileId);
      storage.taskrc
          .addTaskrc('taskd.server=   \ntaskd.credentials=org/user/key\n');
      final contents = storage.taskrc.readTaskrc();
      expect(contents, isNotNull);
      expect(SettingsController.hasValidTaskServerConfig(contents), false);
    });

    test(
        'TaskServer configured when both taskd.server and taskd.credentials present',
        () {
      final profileId = profiles.addProfile();
      profiles.setCurrentProfile(profileId);
      final storage = profiles.getStorage(profileId);
      storage.taskrc.addTaskrc(
          'taskd.server=example.com:53589\ntaskd.credentials=org/user/key\n');
      final contents = storage.taskrc.readTaskrc();
      expect(contents, isNotNull);
      expect(SettingsController.hasValidTaskServerConfig(contents), true);
    });

    test('Different profiles have independent TaskServer configurations', () {
      final profile1 = profiles.addProfile();
      profiles.setCurrentProfile(profile1);
      final storage1 = profiles.getStorage(profile1);
      storage1.taskrc.addTaskrc(
          'taskd.server=server1.com:53589\ntaskd.credentials=org/user1/key\n');

      final profile2 = profiles.addProfile();
      profiles.setCurrentProfile(profile2);
      final storage2 = profiles.getStorage(profile2);
      storage2.taskrc.addTaskrc(
          'taskd.server=server2.com:53589\ntaskd.credentials=org/user2/key\n');

      profiles.setCurrentProfile(profile1);
      expect(
          SettingsController.hasValidTaskServerConfig(
              storage1.taskrc.readTaskrc()),
          true);

      profiles.setCurrentProfile(profile2);
      expect(
          SettingsController.hasValidTaskServerConfig(
              storage2.taskrc.readTaskrc()),
          true);
    });
  });
}