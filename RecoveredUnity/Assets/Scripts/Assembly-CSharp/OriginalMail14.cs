// C#, OriginalMail14.cs, Unity 6000.6/iOS; native ARM64 ctor RVA 0xE65AE8.
using System;
using System.Collections.Generic;

[Serializable]
public sealed class OriginalMail14
{
    public string id;
    public string title;
    public string sender;
    public string date;
    public string body;
    public bool read;
    public bool claimed;
    public List<OriginalMailAttachment14> attachments = new List<OriginalMailAttachment14>();
}
