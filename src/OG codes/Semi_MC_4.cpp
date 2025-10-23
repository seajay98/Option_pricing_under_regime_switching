// 10/18/2005, 10/20/2005
/* This program implements the semi Monte-Carlo algorithm for 
   European call pricing based on the switiching GBM model. For
   each sample path of the MC, BS price is calculated analytically.
   The price is then computed as the average of these sample-path
   dependent prices.

   4-state case.
   
   The purpose is to provide a benchmark that is used to compare
   with the near-optimal FFT algorithm (the 4 states are aggregated 
   into 2 state).

   When parameters are set to be the same value for different states,
   it gives the correct option prices (at, in, and out-of-the money).

*/

#include <iostream>
#include<math.h>
#include "random.h"
#include<time.h>

class utility {
public:
	static const double e;
	static const double pi;
	static double Cum_Norm_PDF(double x);
};

const double utility::e=2.718281828459045;
const double utility::pi=3.141592653589793;

//  This function produces the culmulative
//	normal distribution function. The algorithm
//  is taken from Hull's book, page 252. The 
//  implementation is correct and was tested 
//  by using the example in page 253.

double utility::Cum_Norm_PDF(double x) 
{
 	double a[]={0.2316419, 0.319381530, -0.356563782, 
		1.781477937, -1.821255978, 1.330274429};
 	double x0=(x>0)? x:(-x);
	double k=1.0/(1.0+x0*a[0]);
	double Nx=pow(e, (-x0*x0/2))/sqrt(2.0*pi);
	double value=0.0;

 	for (int i=5;i>0; i--)
		value = (value+a[i])*k;
 	value = 1.0-Nx*value;
	if (x<0) value=1.0-value;  
	return value;
}

int main()
{
// Option parameters:
	double sigma[5];          // Volatility
	double r[5];              // Interest rate
		sigma[1]=0.80; sigma[2]=0.30; sigma[3]=0.60; sigma[4]=0.2;
		r[1]=0.03; r[2]=0.10; r[3]=0.05; r[4]=0.15;
	double S=100;             // Initial stock price
	double Dk=0.3;                // log-strike 
	double K=S*pow((utility::e),(Dk));   // Strike price
	double T=1.0;             // Maturity
	double C=0;               // Option price
	double cpath;             // Sample path price

// Markov chain:
    int alpha;                    // state value
    double Q[5][5];               // generator
	double eps=0.01;              // small parameter epsilon
	double lamda1=5.0;
	double lamda2=3.0;
	double mu1=4.0;               //general bear market (2 years)
	double mu2=2.5;               //general bull market (5 years)
	int i, j;                     //working variables
	for (i=1; i<=4; ++i)
		for (j=1; j<=4; ++j)
			Q[i][j]=0.0;
	Q[1][1]=-mu1-lamda1/eps;
	Q[1][2]=lamda1/eps;
	Q[1][3]=mu1;
	Q[2][1]=lamda2/eps;
	Q[2][2]=-mu1-lamda2/eps;
	Q[2][4]=mu1;
	Q[3][1]=mu2;
	Q[3][3]=-mu2-lamda1/eps;
	Q[3][4]=lamda1/eps;
	Q[4][2]=mu2;
	Q[4][3]=lamda2/eps;
	Q[4][4]=-mu2-lamda2/eps;

	double V;                 // Sample path volotlity
	double R;                 // Sample path interest rate
	double s2[5];
		s2[1]=sigma[1]*sigma[1];
		s2[2]=sigma[2]*sigma[2];
		s2[3]=sigma[3]*sigma[3];
		s2[4]=sigma[4]*sigma[4];

	long seedMC=-299;   // 299         // Seed for Markov chain sojourns
    long seedjump=-47;           // Seed for Markov jumps
	double t;
	double tjump;             // Next jump 
	double p;                 // Jump probability
	long N=100000;               // Number of sample paths
	long k;
	double d1, d2, pdf1, pdf2, temp;

	for (k=1; k<=N; ++k) {
		t=0; V=0; R=0;
		alpha=4;

// Generate a sample path of MC between t=0 and t=T and 
// calculte the sample path interest rate and volatility.

		do {
			p=ranMC(&seedMC);
			tjump = log(1.0-p)/Q[alpha][alpha]; 
			t += tjump;
			if (t<=T) {
				V += s2[alpha]*tjump;
				R += r[alpha]*tjump;
			}
			else {
				V += s2[alpha]*(tjump-t+T);
				R += r[alpha]*(tjump-t+T);
			}
			p=ranMC(&seedjump);
			switch (alpha) {
		    case 1:
			    if (p<-Q[1][2]/Q[1][1]) alpha=2;
			    else alpha=3;
				break;
		    case 2:
				if (p<-Q[2][1]/Q[2][2]) alpha=1;
				else alpha=4;
				break;
			case 3:
				if (p<-Q[3][1]/Q[3][3]) alpha=1;
				else alpha=4;
				break;
			case 4:
				if (p<-Q[4][2]/Q[4][4]) alpha=2;
				else alpha=3;
				break;
			}
		} while (t<T);

// Calculate the BS price for the kth sample path
		temp=sqrt(V);
 		d1=(log(S/K)+R+V/2.0)/temp;
 	    d2=d1-temp;
 	    pdf1=utility::Cum_Norm_PDF(d1);
 	    pdf2=utility::Cum_Norm_PDF(d2);
 		cpath=S*pdf1-K*pow((utility::e),(-R))*pdf2;
		C += cpath;		
	}
	C /= N;
	cout<<"C= "<<C<<"          K="<<K<<endl;	
	return 0;
}

// End of program

