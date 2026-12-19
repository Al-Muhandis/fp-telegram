unit testtgfailures;

{
  Unit tests for the tgfailures unit: classification of the Telegram API
  error descriptions into TBotErrorKind. No network activity.
}

{$mode objfpc}{$H+}
{$codepage UTF8}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tgfailures;

type

  { TTestTgFailures }

  TTestTgFailures = class(TTestCase)
  private
    procedure CheckKind(AExpected: TBotErrorKind; ACode: Integer;
      const ADescription: String);
  published
    procedure ChatNotFoundTest;
    procedure BotBlockedTest;
    procedure CantInitiateTest;
    procedure NoRestrictRightsTest;
    procedure MessageUndeletableTest;
    procedure UserPrivacyRestrictedTest;
    procedure UnknownDescriptionTest;
    procedure EmptyDescriptionTest;
    procedure SuccessIsNoneTest;
  end;

implementation

procedure TTestTgFailures.CheckKind(AExpected: TBotErrorKind; ACode: Integer;
  const ADescription: String);
begin
  AssertEquals(ADescription, Integer(AExpected),
    Integer(ClassifyBotError(ACode, ADescription)));
end;

procedure TTestTgFailures.ChatNotFoundTest;
begin
  CheckKind(ekChatNotFound, 400, 'Bad Request: chat not found');
  CheckKind(ekChatNotFound, 400, 'chat not found');
  CheckKind(ekChatNotFound, 400, 'CHAT NOT FOUND');
end;

procedure TTestTgFailures.BotBlockedTest;
begin
  CheckKind(ekBotBlocked, 403, 'Forbidden: bot was blocked by the user');
  CheckKind(ekBotBlocked, 403, 'bot was blocked by the user');
  CheckKind(ekBotBlocked, 403, 'BOT WAS BLOCKED BY THE USER');
end;

procedure TTestTgFailures.CantInitiateTest;
begin
  CheckKind(ekCantInitiate, 403,
    'Forbidden: bot can''t initiate conversation with a user');
  CheckKind(ekCantInitiate, 403, 'can''t initiate conversation with a bot');
  CheckKind(ekCantInitiate, 403, 'CAN''T INITIATE CONVERSATION WITH A BOT');
end;

procedure TTestTgFailures.NoRestrictRightsTest;
begin
  CheckKind(ekNoRestrictRights, 400,
    'Bad Request: not enough rights to restrict/unrestrict chat member');
  CheckKind(ekNoRestrictRights, 400,
    'not enough rights to restrict/unrestrict chat member');
  CheckKind(ekNoRestrictRights, 400, 'NOT ENOUGH RIGHTS TO RESTRICT/UNRESTRICT CHAT MEMBER');
end;

procedure TTestTgFailures.MessageUndeletableTest;
begin
  CheckKind(ekMessageUndeletable, 400, 'Bad Request: message can''t be deleted');
  CheckKind(ekMessageUndeletable, 400, 'message can''t be deleted');
end;

procedure TTestTgFailures.UserPrivacyRestrictedTest;
begin
  CheckKind(ekUserPrivacyRestricted, 400, 'Bad Request: BUTTON_USER_PRIVACY_RESTRICTED');
  CheckKind(ekUserPrivacyRestricted, 400, 'BUTTON_USER_PRIVACY_RESTRICTED');
  CheckKind(ekUserPrivacyRestricted, 400, 'button_user_privacy_restricted');
end;

procedure TTestTgFailures.UnknownDescriptionTest;
begin
  CheckKind(ekUnknown, 400, 'Bad Request: message text is empty');
  CheckKind(ekUnknown, 403, 'the group has been migrated');
end;

procedure TTestTgFailures.EmptyDescriptionTest;
begin
  CheckKind(ekUnknown, 400, '');
  CheckKind(ekUnknown, 403, '');
end;

procedure TTestTgFailures.SuccessIsNoneTest;
begin
  CheckKind(ekNone, 0, '');
  // the code dominates: error_code=0 means success even with a leftover text
  CheckKind(ekNone, 0, 'chat not found');
end;

initialization
  RegisterTest(TTestTgFailures);

end.
