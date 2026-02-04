import 'dart:async';

import 'package:carrotquest_sdk/carrotquest_sdk.dart';
//import 'package:carrotquest_sdk/theme/theme.dart';
import 'package:carrotquest_sdk/user_property/carrot_user_property.dart';
import 'package:carrotquest_sdk/user_property/ecommerce_user_property.dart';
import 'package:carrotquest_sdk/user_property/user_property.dart';
import 'package:carrotquest_sdk_example/domain/get_hash_use_case.dart';
import 'package:carrotquest_sdk_example/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  bool isCarrotPush = Carrot.isCarrotQuestPush(message.data);
  if (isCarrotPush) {
    Carrot.sendFirebasePushNotification(message.data);
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _carrot = Carrot();

  //TODO: Указать данные своего аппа

  final String _appId = "1111";
  final String _apiKey = "1111-xxxxxxxxxxxxxx";
  final String _userAuthKey = "userauthkey-1111-qqqqqqqqqqqqqqqqqqqqqqq";

  final String _appGroup = "group.cq.TEST";

  int unreadConversationsCount = 0;

  @override
  void initState() {
    super.initState();

    _initCarrotSdk().then((value) async {});
  }

  Future<void> _initCarrotSdk() {
    return Future.delayed(const Duration(seconds: 3)).then((x) {
      return Carrot.setup(_appId, _apiKey, appGroup: _appGroup)
          .then((value) async {
        Carrot.getUnreadConversationsCountStream().listen((count) {
          unreadConversationsCount = count;
          setState(() {});
        });

        await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform);

        FirebaseMessaging.onBackgroundMessage(
            _firebaseMessagingBackgroundHandler);

        String? token = await FirebaseMessaging.instance.getToken();

        if (token != null && token.isNotEmpty) {
          await Carrot.sendFcmToken(token);

          FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
            bool isCarrotPush = Carrot.isCarrotQuestPush(message.data);
            if (isCarrotPush) {
              Carrot.sendFirebasePushNotification(message.data);
            }
          });
        }
      });
    });
  }

  /// Auth user
  void _auth(BuildContext con) {
    TextEditingController controller = TextEditingController();
    showModalBottomSheet(
      context: con,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
              right: 32,
              top: 24,
              left: 32,
              bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                    hintText: "Input your id (phone, email, etc.)",
                    border: OutlineInputBorder()),
                controller: controller,
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  String id = controller.text;

                  if (id.isEmpty) {
                    return;
                  }

                  Carrot.auth(id, userAuthKey: _userAuthKey).then((carrotId) {
                    String message = carrotId ?? "id - null";
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(message),
                    ));
                    Navigator.pop(context);
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: const Text("OK"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Auth user by hash
  void _authHash(BuildContext con) {
    TextEditingController controller = TextEditingController();
    controller.text = "";
    showModalBottomSheet(
      context: con,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) {
        controller.text = "";
        return Padding(
          padding: EdgeInsets.only(
              right: 32,
              top: 24,
              left: 32,
              bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                    hintText: "Input your id (phone, email, etc.)",
                    border: OutlineInputBorder()),
                controller: controller,
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  String id = controller.text;

                  if (id.isEmpty) {
                    return;
                  }

                  getHash(id).then((hash) {
                    Carrot.auth(id, userHash: hash).then((value) {
                      Navigator.pop(context);
                    });
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: const Text("OK"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _changeSystemProperty(BuildContext con) {
    TextEditingController controller = TextEditingController();
    UserProperty? selectedProp;

    showModalBottomSheet(
      context: con,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) {
        final List<DropdownMenuEntry<UserProperty>> entries =
            <DropdownMenuEntry<UserProperty>>[];

        for (var element in CarrotProperty.values) {
          entries.add(DropdownMenuEntry(
              value: CarrotUserProperty(property: element, value: ""),
              label: element.name));
        }

        return Padding(
          padding: EdgeInsets.only(
              right: 32,
              top: 24,
              left: 32,
              bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownMenu(
                label: const Text("System user property"),
                onSelected: (value) {
                  selectedProp = value;
                },
                dropdownMenuEntries: entries,
              ),
              const SizedBox(height: 8),
              TextField(
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                    hintText: "Value", border: OutlineInputBorder()),
                controller: controller,
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  if (selectedProp == null) {
                    return;
                  }
                  String valueProperty = controller.text;
                  if (valueProperty.isEmpty) {
                    return;
                  }

                  if (selectedProp is CarrotUserProperty) {
                    _carrot
                        .setUserProperty((selectedProp as CarrotUserProperty)
                            .copyWith(newValue: valueProperty))
                        .then((value) => Navigator.pop(con));
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: const Text("OK"),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  void _unsubscribePushNotifications(BuildContext con) {
    showModalBottomSheet(
      context: con,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
                right: 32,
                top: 24,
                left: 32,
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextButton(
                  onPressed: () {
                    Carrot.pushNotificationsUnsubscribe()
                        .then((value) => Navigator.pop(con))
                        .onError((error, stackTrace) => Navigator.pop(con));
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: const Text("Unsubscribe all push notifications"),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Carrot.pushCampaignsUnsubscribe()
                        .then((value) => Navigator.pop(con))
                        .onError((error, stackTrace) => Navigator.pop(con));
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child:
                        const Text("Unsubscribe campaigns push notifications"),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  void _changeEcommerceProperty(BuildContext con) {
    TextEditingController controller = TextEditingController();
    UserProperty? selectedProp;

    showModalBottomSheet(
      context: con,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) {
        final List<DropdownMenuEntry<UserProperty>> entries =
            <DropdownMenuEntry<UserProperty>>[];

        for (var element in EcommerceProperty.values) {
          entries.add(DropdownMenuEntry(
              value: EcommerceUserProperty(property: element, value: ""),
              label: element.name));
        }

        return Padding(
          padding: EdgeInsets.only(
              right: 32,
              top: 24,
              left: 32,
              bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownMenu(
                label: const Text("Ecommerce user property"),
                onSelected: (value) {
                  selectedProp = value;
                },
                dropdownMenuEntries: entries,
              ),
              const SizedBox(height: 8),
              TextField(
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                    hintText: "Value", border: OutlineInputBorder()),
                controller: controller,
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  if (selectedProp == null) {
                    return;
                  }
                  String valueProperty = controller.text;
                  if (valueProperty.isEmpty) {
                    return;
                  }

                  if (selectedProp is EcommerceUserProperty) {
                    _carrot
                        .setUserProperty((selectedProp as EcommerceUserProperty)
                            .copyWith(newValue: valueProperty))
                        .then((value) => Navigator.pop(con));
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: const Text("OK"),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  void _changeCustomProperty(BuildContext con) {
    TextEditingController nameController = TextEditingController();
    TextEditingController valueController = TextEditingController();
    showModalBottomSheet(
      context: con,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
              right: 32,
              top: 24,
              left: 32,
              bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              TextField(
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                    hintText: "Name", border: OutlineInputBorder()),
                controller: nameController,
              ),
              const SizedBox(height: 8),
              TextField(
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                    hintText: "Value", border: OutlineInputBorder()),
                controller: valueController,
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  String nameProperty = nameController.text;
                  String valueProperty = valueController.text;
                  if (nameProperty.isEmpty || valueProperty.isEmpty) {
                    return;
                  }

                  _carrot
                      .setUserProperty(UserProperty(
                          name: nameProperty, value: valueProperty))
                      .then((value) => Navigator.pop(con));
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: const Text("OK"),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  void _showTrackScreenBottomSheet(BuildContext con) {
    showModalBottomSheet(
      context: con,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: DropdownButton(
            hint: const Text("Select a screen"),
            isExpanded: true,
            items: const [
              DropdownMenuItem(value: "screen1", child: Text("screen1")),
              DropdownMenuItem(value: "screen2", child: Text("screen2")),
              DropdownMenuItem(value: "screen3", child: Text("screen3")),
              DropdownMenuItem(value: "card", child: Text("card")),
              DropdownMenuItem(value: "profile", child: Text("profile")),
              DropdownMenuItem(value: "abc", child: Text("abc")),
              DropdownMenuItem(value: "abcd", child: Text("abcd")),
            ],
            onChanged: (screen) {
              if (screen != null) {
                Carrot.trackScreen(screen);
                Navigator.pop(context);
              }
            },
          ),
        );
      },
    );
  }

  void _showSetThemeBottomSheet(BuildContext con) {
    showModalBottomSheet(
      context: con,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: DropdownButton(
            hint: const Text("Select a theme"),
            isExpanded: true,
            items: const [
              // DropdownMenuItem(value: CarrotTheme.light, child: Text("Light")),
              // DropdownMenuItem(value: CarrotTheme.dark, child: Text("Dark")),
              // DropdownMenuItem(
              //     value: CarrotTheme.fromMobile, child: Text("From Device")),
              // DropdownMenuItem(
              //     value: CarrotTheme.fromWeb, child: Text("From Web")),
            ],
            onChanged: (theme) {
              // if (theme != null) {
              //   Carrot.setTheme(theme);
              //   Navigator.pop(context);
              // }
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        localizationsDelegates: const [
          DefaultMaterialLocalizations.delegate,
          DefaultCupertinoLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        home: Scaffold(
            resizeToAvoidBottomInset: true,
            appBar: AppBar(
              title: const Text('Carrot quest SDK example app'),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () {
                Carrot.openChat();
              },
              label: Text(unreadConversationsCount.toString()),
              icon: const Icon(Icons.chat),
            ),
            body: Builder(builder: (mContext) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextButton(
                      onPressed: () {
                        Carrot.trackEvent("Tap button",
                            params: {"Button": "Auth user"});
                        _auth(mContext);
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Auth user"),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Carrot.trackEvent("Tap button",
                            params: {"Button": "Auth user by hash"});
                        _authHash(mContext);
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Auth user by hash"),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Carrot.trackEvent("Tap button",
                            params: {"Button": "Change system properties"});
                        _changeSystemProperty(mContext);
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Change system properties"),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Carrot.trackEvent("Tap button",
                            params: {"Button": "Change ecommerce properties"});
                        _changeEcommerceProperty(mContext);
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Change ecommerce properties"),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Carrot.trackEvent("Tap button",
                            params: {"Button": "Change custom properties"});
                        _changeCustomProperty(mContext);
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Change custom properties"),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Carrot.trackEvent("Tap button");
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Show push"),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Carrot.trackEvent("Tap button", params: {
                          "Button": "Unsubscribe push notifications"
                        });
                        _unsubscribePushNotifications(mContext);
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Unsubscribe push notifications"),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        _showTrackScreenBottomSheet(mContext);
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Simulate screen tracking"),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        _showSetThemeBottomSheet(mContext);
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Set theme"),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Carrot.trackEvent("Tap button",
                            params: {"Button": "Log out"}).then((value) {
                          Carrot.logOut();
                        });
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text("Log out"),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              );
            })));
  }
}
