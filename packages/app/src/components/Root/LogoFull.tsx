import React from 'react';
import { makeStyles } from '@material-ui/core';

const useStyles = makeStyles({
  container: {
    display: 'flex',
    alignItems: 'center',
    height: 30,
  },
  k: {
    fontWeight: 900,
    fontSize: 28,
    color: '#7df3e1',
    marginRight: 4,
    fontFamily: '"Orbitron", "Roboto", sans-serif',
    letterSpacing: -2,
  },
  text: {
    fontWeight: 700,
    fontSize: 20,
    color: '#fff',
    fontFamily: '"Rajdhani", "Roboto", sans-serif',
    letterSpacing: 1,
  },
  backstage: {
    fontWeight: 300,
    fontSize: 16,
    color: 'rgba(255, 255, 255, 0.6)',
    marginLeft: 8,
    fontFamily: '"Roboto", sans-serif',
  },
});

const LogoFull = () => {
  const classes = useStyles();

  return (
    <div className={classes.container}>
      <span className={classes.k}>K</span>
      <span className={classes.text}>knowmadmood</span>
      <span className={classes.backstage}>| Backstage</span>
    </div>
  );
};

export default LogoFull;
