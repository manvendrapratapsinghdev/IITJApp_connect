// This file documents the new GoogleSignIn API usage for v7.x
// Source: https://pub.dev/packages/google_sign_in/changelog
//        https://pub.dev/documentation/google_sign_in/latest/google_sign_in/GoogleSignIn-class.html

/*
In google_sign_in 7.x, the API is now static. You should use:

import 'package:google_sign_in/google_sign_in.dart';

final GoogleSignInAccount? account = await GoogleSignIn.signIn();

// To sign out:
await GoogleSignIn.signOut();

// You can also pass scopes as arguments to signIn:
final GoogleSignInAccount? account = await GoogleSignIn.signIn(scopes: ['email', 'profile']);
*/
