unit tgfailures;

{ Classification of the Telegram Bot API error responses.
  Pure offline logic: no network, no sender dependency. Lets the consumers
  stop matching raw LastErrorDescription texts by hand.

  The patterns are matched case-insensitively as substrings, so the
  'Bad Request: ' / 'Forbidden: ' prefixes and Telegram's occasional
  re-capitalization of the descriptions do not matter. }

{$mode objfpc}{$H+}

interface

type
  { Kind of the last failed API request, see ClassifyBotError }
  TBotErrorKind = (
    ekNone,                  // the last request succeeded, nothing to classify
    ekChatNotFound,          // 'chat not found'
    ekBotBlocked,            // 'bot was blocked by the user'
    ekCantInitiate,          // "can't initiate conversation with a user/bot"
    ekNoRestrictRights,      // 'not enough rights to restrict/unrestrict chat member'
    ekMessageUndeletable,    // "message can't be deleted": no rights OR the message
                             // is older than 48 hours, the API text is the same and
                             // the library cannot (and should not) distinguish them
    ekUserPrivacyRestricted, // 'BUTTON_USER_PRIVACY_RESTRICTED': the target's privacy
                             // settings cut the inline tg://user button
    ekUnknown                // a failed request that matches no known pattern
  );

{ Classifies an API error by its error_code / description pair.
  ACode=0 means the request succeeded and yields ekNone regardless of the
  description; an unrecognized description yields ekUnknown. }
function ClassifyBotError(ACode: Integer; const ADescription: String): TBotErrorKind;

implementation

function ClassifyBotError(ACode: Integer; const ADescription: String): TBotErrorKind;
var
  lDescription: String;
begin
  if ACode=0 then
    Exit(ekNone);
  lDescription:=LowerCase(ADescription);
  if Pos('chat not found', lDescription)>0 then
    Exit(ekChatNotFound);
  if Pos('bot was blocked by the user', lDescription)>0 then
    Exit(ekBotBlocked);
  if Pos('can''t initiate conversation', lDescription)>0 then
    Exit(ekCantInitiate);
  if Pos('not enough rights to restrict', lDescription)>0 then
    Exit(ekNoRestrictRights);
  if Pos('message can''t be deleted', lDescription)>0 then
    Exit(ekMessageUndeletable);
  if Pos('button_user_privacy_restricted', lDescription)>0 then
    Exit(ekUserPrivacyRestricted);
  Result:=ekUnknown;
end;

end.
