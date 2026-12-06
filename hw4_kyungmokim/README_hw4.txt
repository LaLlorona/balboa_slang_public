The location of the scenes you designed and your renderings of the scene.

I dropped a cloth on a bulked up pikacu.

the code for rendering animation is like this.

uv run python main.py 4_6 scenes/hw4/pikachu.py 

You can check the recorded animation file of thie rendering on 

"outputs\hw_4_7_pikachu.mp4"

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

source of the 3d model:

I downloaded the 3d model of the cute pikachu from

https://www.printables.com/model/7494-ultra-swole-pikachu
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

AI Usage acknoweldgement

I used AI for 

understanding concepts: when implementing 4_5, it was hard to visualize the relationship between tangent correction, normal correction and the impact of static friction / kinetic friction between them.

So I used AI to make an interactive example to understand this concept.

"tangent_normal_example.png"

is the interactive example. 

Debugging purpose: when implementing 4_6, I updated the 'signed distance' from the triangle when traversing root nodes. However, I needed to use the signed distance of the triangle 
that has the smallest 'unsigned distance'. Therefore, the cloth simulation kept freaking out at my first attempt.
I used AI to debug this issue, and moved the part that updates the signed distance outside of the while loop.




