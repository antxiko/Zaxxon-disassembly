# The robot

![the robot](imagenes/robot.png)

*Without the missile and with it. Here it is whole: in the game you see fewer pieces at once, because the MSX does not paint more than four sprites per line.*

It waits at the end of the last fortress. It comes forward sixteen steps, **launches the missile** and leaves.

## There are two ways to kill it

![through the missile](imagenes/juego_robot_muere_por_el_misil.gif)

**Fifteen shots at the missile**, while it still carries it (`misil_del_robot`, 0x656F). It is 200 more points.

![through the hole](imagenes/juego_robot_muere_por_el_brazo.gif)

**Twenty-two shots at the round hole** in the middle.

The shots also push it.

## And if you do not kill it

![it leaves](imagenes/juego_robot_se_va.gif)

**Nothing happens.** It goes away, the same music plays and the next round starts, without the 1,000 points (`robot_fuera`, 0x60C1).

## Why it is so hard

The robot **only counts the first of your four shots**. If another one hits it, it hardly ever notices. In our games, 91 shots at the hole counted and 53 did not. It is a bug: the game always looks at the state of the first one, even if it was another that hit.
