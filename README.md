# Options Pricing with a Regime Switching Market
This repository and write up is my Master's thesis in Financial Mathematics at the University of Dayton, for which I was awarded the graduate student showcasae award (2022). 
In it, I analyze applying feed forward neural networks to financial options pricing under a regime switching market model.
Sometimes the market is great and sometimes it's just bad--having different regimes to characterize these and characterizing this regime with a Markov process allows market models to capture this intuition. Options pricing with this more complicated market model, however, no longer admit full closed form solutions, so we rely on semi-Monte Carlo simulations to derive proper assets prices and neural networks to robustly interpolate between the noise.

## Contributors
[Charles Destefani](https://www.linkedin.com/in/cj-destefani/) is the primary author, and
[Dr. Ruihua Liu](https://udayton.edu/directory/artssciences/mathematics/liu_ruihua.php) was the author's advisor.
