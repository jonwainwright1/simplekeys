#NoEnv

SendMode Input
SetWorkingDir %A_ScriptDir%

SetKeyDelay, 0, 50

CurrentIndex := 0
EstimatedLineSize = 24
    
; Core - F1
; Compression - F2





F8::
{
    URL := "https://k4nrzqqppg.execute-api.us-east-1.amazonaws.com/default/MiningStream"
    HttpObj := ComObjCreate("WinHttp.WinHttpRequest.5.1")

    System := "Gaha"
    TotalBelts := 11
    BeltNumber := 1




    HttpObj.Open("POST", URL, 0)
    HttpObj.SetRequestHeader("Content-Type", "application/json")


    json_str := "{""Director"": ""Test Name"", ""Pilots"": [""Test Name 2"", ""Test Name 3""], ""System"": """ System """, ""BeltNumber"": """ BeltNumber """, ""TotalBelts"": """ TotalBelts """}"

    HttpObj.Send(json_str)

    MsgBox, %Body%
    Result := HttpObj.ResponseText
    Status := HttpObj.Status
    msgbox % "status: " status "`n`nresult: " result


}
return
