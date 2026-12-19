// C#, PatrolTask15.cs, Unity 6000.6/iOS; native ARM64 ctor RVA 0xE88C30.
using System;
using System.Collections.Generic;

[Serializable]
public sealed class PatrolTask15
{
    public int up;
    public int down;
    public int lv = 1;
    public int hero;
    public int state = -1;
    public int attType;
    public int attVal;
    public int seconds = 60;
    public long power = 1000L;
    public long start;
    public List<int> heroes = new List<int>();
}
