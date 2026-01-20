import React from 'react';
import {
  Grid,
  makeStyles,
  Typography,
  Box,
  Card,
  CardActionArea,
  CardContent,
} from '@material-ui/core';
import HomeIcon from '@material-ui/icons/Home';
import ExtensionIcon from '@material-ui/icons/Extension';
import LibraryBooks from '@material-ui/icons/LibraryBooks';
import CreateComponentIcon from '@material-ui/icons/AddCircleOutline';
import { useNavigate } from 'react-router-dom';

const useStyles = makeStyles(theme => ({
  root: {
    padding: theme.spacing(4),
    minHeight: '100%',
    background: 'radial-gradient(circle at 2% 10%, rgba(125, 243, 225, 0.05) 0%, transparent 50%), radial-gradient(circle at 98% 90%, rgba(125, 243, 225, 0.05) 0%, transparent 50%)',
  },
  hero: {
    display: 'flex',
    flexDirection: 'column',
    alignItems: 'center',
    justifyContent: 'center',
    textAlign: 'center',
    marginBottom: theme.spacing(8),
    padding: theme.spacing(6),
    borderRadius: theme.shape.borderRadius,
    background: 'rgba(255, 255, 255, 0.02)',
    backdropFilter: 'blur(20px)',
    border: '1px solid rgba(255, 255, 255, 0.05)',
    boxShadow: '0 8px 32px 0 rgba(0, 0, 0, 0.37)',
  },
  logo: {
    width: 280,
    height: 'auto',
    marginBottom: theme.spacing(4),
    filter: 'drop-shadow(0 0 15px rgba(125, 243, 225, 0.3))',
  },
  title: {
    fontWeight: 800,
    background: 'linear-gradient(90deg, #7df3e1 0%, #1e88e5 100%)',
    WebkitBackgroundClip: 'text',
    WebkitTextFillColor: 'transparent',
    letterSpacing: '-0.02em',
    marginBottom: theme.spacing(2),
  },
  subtitle: {
    opacity: 0.7,
    maxWidth: 600,
    fontSize: '1.2rem',
    lineHeight: 1.6,
  },
  card: {
    height: '100%',
    background: 'rgba(255, 255, 255, 0.03)',
    backdropFilter: 'blur(10px)',
    border: '1px solid rgba(255, 255, 255, 0.05)',
    transition: 'all 0.3s cubic-bezier(0.4, 0, 0.2, 1)',
    '&:hover': {
      transform: 'translateY(-8px)',
      background: 'rgba(255, 255, 255, 0.05)',
      borderColor: 'rgba(125, 243, 225, 0.4)',
      boxShadow: '0 12px 20px rgba(0, 0, 0, 0.4)',
    },
  },
  cardIcon: {
    fontSize: 40,
    color: '#7df3e1',
    marginBottom: theme.spacing(2),
  },
}));

export const HomePage = () => {
  const classes = useStyles();
  const navigate = useNavigate();

  const actions = [
    { title: 'Catalog', icon: <ExtensionIcon className={classes.cardIcon} />, description: 'Explore and manage your software services, APIs, and resources.', path: '/catalog' },
    { title: 'Documentation', icon: <LibraryBooks className={classes.cardIcon} />, description: 'High-quality technical documentation for all your components.', path: '/docs' },
    { title: 'Scaffolder', icon: <CreateComponentIcon className={classes.cardIcon} />, description: 'Create new projects from standardized templates in minutes.', path: '/create' },
    { title: 'Search', icon: <HomeIcon className={classes.cardIcon} />, description: 'Quickly find what you need across the entire software ecosystem.', path: '/search' },
  ];

  return (
    <div className={classes.root}>
      <Grid container justifyContent="center">
        <Grid item xs={12} lg={10}>
          <Box className={classes.hero}>
            <img src="knowmadmood-logo.png" alt="knowmadmood" className={classes.logo} />
            <Typography variant="h2" className={classes.title}>
              Internal Developer Portal
            </Typography>
            <Typography variant="body1" className={classes.subtitle}>
              Empowering <strong>knowmadmood</strong> engineers with a unified platform for discovery,
              orchestration, and self-service.
            </Typography>
          </Box>

          <Grid container spacing={4}>
            {actions.map((action, index) => (
              <Grid item xs={12} sm={6} md={3} key={index}>
                <Card className={classes.card}>
                  <CardActionArea onClick={() => navigate(action.path)} style={{ height: '100%', padding: '24px' }}>
                    <CardContent style={{ padding: 0 }}>
                      {action.icon}
                      <Typography variant="h5" gutterBottom style={{ fontWeight: 700 }}>
                        {action.title}
                      </Typography>
                      <Typography variant="body2" color="textSecondary">
                        {action.description}
                      </Typography>
                    </CardContent>
                  </CardActionArea>
                </Card>
              </Grid>
            ))}
          </Grid>
        </Grid>
      </Grid>
    </div>
  );
};
